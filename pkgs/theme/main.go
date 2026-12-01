// Command theme switches Ghostty's light/dark window theme without touching
// the operating system appearance. Ghostty re-reports the new mode to running
// programs (DEC 2031), which is how Helix's adaptive theme follows along.
package main

import (
	"errors"
	"fmt"
	"os"
	"os/exec"
	"path/filepath"
	"strconv"
	"strings"
	"syscall"
	"unicode"
)

const usage = "usage: theme [light|dark|toggle]"

func main() {
	if err := run(os.Args[1:]); err != nil {
		fmt.Fprintln(os.Stderr, "theme:", err)
		os.Exit(1)
	}
}

func run(args []string) error {
	if len(args) > 1 {
		return errors.New(usage)
	}

	verb := "toggle"
	if len(args) == 1 {
		verb = args[0]
	}

	stateDir := filepath.Join(stateHome(), "theme")
	statePath := filepath.Join(stateDir, "mode")

	mode, err := resolveMode(verb, statePath)
	if err != nil {
		return err
	}

	if err := writeModeFiles(mode); err != nil {
		return err
	}

	reloadGhostty()

	return nil
}

func stateHome() string {
	return xdgDir("XDG_STATE_HOME", filepath.Join(".local", "state"))
}

func configHome() string {
	return xdgDir("XDG_CONFIG_HOME", ".config")
}

func xdgDir(env, fallback string) string {
	if dir := os.Getenv(env); dir != "" {
		return dir
	}
	home, _ := os.UserHomeDir()
	return filepath.Join(home, fallback)
}

// resolveMode turns a verb into the mode to apply. "toggle" flips the mode
// recorded in statePath, defaulting to dark when no state exists yet.
func resolveMode(verb, statePath string) (string, error) {
	switch verb {
	case "light", "dark":
		return verb, nil
	case "toggle":
		current := "dark"
		if b, err := os.ReadFile(statePath); err == nil {
			current = strings.TrimSpace(string(b))
		}
		if current == "light" {
			return "dark", nil
		}
		return "light", nil
	default:
		return "", fmt.Errorf("unknown argument %q\n%s", verb, usage)
	}
}

func writeFile(path, content string) error {
	if err := os.MkdirAll(filepath.Dir(path), 0o755); err != nil {
		return err
	}
	return os.WriteFile(path, []byte(content), 0o644)
}

// writeModeFiles persists the selected mode and the theme-aware config
// fragments consumed by Ghostty, delta and (indirectly) Helix.
func writeModeFiles(mode string) error {
	stateDir := filepath.Join(stateHome(), "theme")
	confPath := filepath.Join(configHome(), "ghostty", "theme.conf")

	if err := writeFile(filepath.Join(stateDir, "mode"), mode+"\n"); err != nil {
		return err
	}

	conf := "# Managed by the `theme` command.\nwindow-theme = " + mode + "\n"
	if err := writeFile(confPath, conf); err != nil {
		return err
	}

	return writeFile(filepath.Join(stateDir, "delta.gitconfig"), deltaConfig(mode))
}

// deltaConfig returns the git-config fragment that keeps delta's diff colors
// and syntax highlighting in sync with the selected Ghostty theme. Git reads
// it through an [include] configured by modules/common/delta.nix.
func deltaConfig(mode string) string {
	if mode == "light" {
		return "[delta]\n\tlight = true\n\tsyntax-theme = Solarized (light)\n"
	}
	return "[delta]\n\tdark = true\n\tsyntax-theme = Solarized (dark)\n"
}

// reloadGhostty asks every running Ghostty process to re-read its config.
// Ghostty then re-applies the light/dark window theme and re-reports the mode
// to programs via DEC 2031.
func reloadGhostty() {
	for _, pid := range ghosttyPIDs() {
		if p, err := os.FindProcess(pid); err == nil {
			_ = p.Signal(syscall.SIGUSR2)
		}
	}
}

// ghosttyPIDs finds processes whose executable is named "ghostty". Parsing
// `ps` is portable across macOS and Linux; the command path may contain
// spaces (e.g. ".../Home Manager Apps/Ghostty.app/Contents/MacOS/ghostty").
func ghosttyPIDs() []int {
	out, err := exec.Command("ps", "-Ao", "pid=,comm=").Output()
	if err != nil {
		return nil
	}

	var pids []int
	for _, line := range strings.Split(string(out), "\n") {
		line = strings.TrimSpace(line)
		sep := strings.IndexFunc(line, unicode.IsSpace)
		if sep < 0 {
			continue
		}
		pidText, comm := line[:sep], strings.TrimSpace(line[sep:])
		if filepath.Base(comm) != "ghostty" {
			continue
		}
		if pid, err := strconv.Atoi(pidText); err == nil {
			pids = append(pids, pid)
		}
	}
	return pids
}
