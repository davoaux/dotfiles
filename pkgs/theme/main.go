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

type themeFile struct {
	path    string
	content string
}

// themeFiles returns the state and config files for mode. The mode file is
// last so a failed config write does not leave the state claiming a mode whose
// fragments were not applied.
func themeFiles(mode string) []themeFile {
	stateDir := filepath.Join(stateHome(), "theme")
	return []themeFile{
		{filepath.Join(configHome(), "ghostty", "theme.conf"), ghosttyConfig(mode)},
		{filepath.Join(stateDir, "delta.gitconfig"), deltaConfig(mode)},
		{filepath.Join(stateDir, "fzfrc"), fzfConfig(mode)},
		{filepath.Join(stateDir, "mode"), mode + "\n"},
	}
}

// writeModeFiles persists the selected mode and the theme-aware config
// fragments consumed by Ghostty, delta, fzf and (indirectly) Helix.
func writeModeFiles(mode string) error {
	for _, f := range themeFiles(mode) {
		if err := writeFile(f.path, f.content); err != nil {
			return fmt.Errorf("write %s: %w", f.path, err)
		}
	}
	return nil
}

func ghosttyConfig(mode string) string {
	return "# Managed by the `theme` command.\nwindow-theme = " + mode + "\n"
}

const (
	fzfGruvboxLight = `--color=bg:#fbf1c7,bg+:#ebdbb2,fg:#504945,fg+:#3c3836
--color=hl:#79740e,hl+:#79740e
--color=info:#b57614,prompt:#076678,pointer:#af3a03
--color=marker:#8f3f71,spinner:#427b58,header:#076678
`
	fzfGruvboxDark = `--color=bg:#282828,bg+:#3c3836,fg:#ebdbb2,fg+:#d5c4a1
--color=hl:#b8bb26,hl+:#b8bb26
--color=info:#fabd2f,prompt:#83a598,pointer:#fe8019
--color=marker:#d3869b,spinner:#8ec07c,header:#83a598
`
)

// fzfConfig returns default fzf options that match the selected Gruvbox
// Ghostty theme. The file is loaded through FZF_DEFAULT_OPTS_FILE, so fzf
// picks up the new colors on its next invocation.
func fzfConfig(mode string) string {
	if mode == "light" {
		return fzfGruvboxLight
	}
	return fzfGruvboxDark
}

// deltaConfig returns the git-config fragment that keeps delta's diff colors
// and syntax highlighting in sync with the selected Ghostty theme. Git reads
// it through an [include] configured by modules/common/delta.nix.
func deltaConfig(mode string) string {
	if mode == "light" {
		return "[delta]\n\tlight = true\n\tsyntax-theme = gruvbox-light\n"
	}
	return "[delta]\n\tdark = true\n\tsyntax-theme = gruvbox-dark\n"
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
