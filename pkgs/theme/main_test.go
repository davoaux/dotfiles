package main

import (
	"os"
	"path/filepath"
	"strings"
	"testing"
)

func TestResolveMode(t *testing.T) {
	statePath := filepath.Join(t.TempDir(), "mode")

	tests := []struct {
		name  string
		verb  string
		state string // contents written before the call; "" means no file
		want  string
	}{
		{name: "explicit light", verb: "light", want: "light"},
		{name: "explicit dark", verb: "dark", want: "dark"},
		{name: "toggle without state", verb: "toggle", want: "light"},
		{name: "toggle from light", verb: "toggle", state: "light\n", want: "dark"},
		{name: "toggle from dark", verb: "toggle", state: "dark\n", want: "light"},
	}

	for _, tt := range tests {
		t.Run(tt.name, func(t *testing.T) {
			_ = os.Remove(statePath)
			if tt.state != "" {
				if err := os.WriteFile(statePath, []byte(tt.state), 0o644); err != nil {
					t.Fatal(err)
				}
			}

			got, err := resolveMode(tt.verb, statePath)
			if err != nil {
				t.Fatalf("resolveMode(%q) error: %v", tt.verb, err)
			}
			if got != tt.want {
				t.Fatalf("resolveMode(%q) = %q, want %q", tt.verb, got, tt.want)
			}
		})
	}
}

func TestResolveModeRejectsUnknownVerb(t *testing.T) {
	if _, err := resolveMode("bogus", filepath.Join(t.TempDir(), "mode")); err == nil {
		t.Fatal("expected an error for an unknown verb")
	}
}

func TestWriteModeFiles(t *testing.T) {
	stateHome := t.TempDir()
	configHome := t.TempDir()
	t.Setenv("XDG_STATE_HOME", stateHome)
	t.Setenv("XDG_CONFIG_HOME", configHome)

	modePath := filepath.Join(stateHome, "theme", "mode")
	deltaPath := filepath.Join(stateHome, "theme", "delta.gitconfig")
	fzfPath := filepath.Join(stateHome, "theme", "fzfrc")
	ghosttyPath := filepath.Join(configHome, "ghostty", "theme.conf")

	for _, mode := range []string{"light", "dark"} {
		if err := writeModeFiles(mode); err != nil {
			t.Fatalf("writeModeFiles(%q): %v", mode, err)
		}

		wantGhostty := "# Managed by the `theme` command.\nwindow-theme = " + mode + "\n"
		checks := map[string]string{
			modePath:    mode + "\n",
			ghosttyPath: wantGhostty,
			deltaPath:   deltaConfig(mode),
			fzfPath:     fzfConfig(mode),
		}
		for path, want := range checks {
			got, err := os.ReadFile(path)
			if err != nil {
				t.Fatalf("reading %s: %v", path, err)
			}
			if string(got) != want {
				t.Errorf("%s = %q, want %q", path, got, want)
			}
		}
	}

	// The dark rewrite must not leave the light delta key behind.
	got, err := os.ReadFile(deltaPath)
	if err != nil {
		t.Fatal(err)
	}
	if strings.Contains(string(got), "light = true") {
		t.Errorf("delta config still contains the light key after switching to dark: %q", got)
	}
}

func TestDeltaConfig(t *testing.T) {
	tests := []struct {
		mode    string
		want    string
		notWant string
	}{
		{
			mode:    "light",
			want:    "[delta]\n\tlight = true\n\tsyntax-theme = Solarized (light)\n",
			notWant: "dark = true",
		},
		{
			mode:    "dark",
			want:    "[delta]\n\tdark = true\n\tsyntax-theme = Solarized (dark)\n",
			notWant: "light = true",
		},
	}

	for _, tt := range tests {
		got := deltaConfig(tt.mode)
		if got != tt.want {
			t.Errorf("deltaConfig(%q) = %q, want %q", tt.mode, got, tt.want)
		}
		if strings.Contains(got, tt.notWant) {
			t.Errorf("deltaConfig(%q) unexpectedly contains %q", tt.mode, tt.notWant)
		}
	}
}

func TestFzfConfig(t *testing.T) {
	tests := []struct {
		mode    string
		want    string
		notWant string
	}{
		{
			mode:    "light",
			want:    "bg:#fdf6e3,bg+:#eee8d5,fg:#657b83,fg+:#586e75",
			notWant: "bg:#002b36",
		},
		{
			mode:    "dark",
			want:    "bg:#002b36,bg+:#073642,fg:#839496,fg+:#93a1a1",
			notWant: "bg:#fdf6e3",
		},
	}

	for _, tt := range tests {
		got := fzfConfig(tt.mode)
		if !strings.Contains(got, tt.want) {
			t.Errorf("fzfConfig(%q) = %q, want it to contain %q", tt.mode, got, tt.want)
		}
		if strings.Contains(got, tt.notWant) {
			t.Errorf("fzfConfig(%q) unexpectedly contains %q", tt.mode, tt.notWant)
		}
	}
}
