package test

import (
	"fmt"
	"os"
	"os/exec"
	"path/filepath"
	"regexp"
	"sort"
	"strings"
)

// The long-lived branches a cluster can track; Lanes inherit wip's settings.
var longLivedBranches = map[string]bool{"main": true, "wip": true}

// A Tracked Branch setting: a ref, branch or revision line naming a
// long-lived branch, commented out or not.
var branchPinLine = regexp.MustCompile(`(?m)^\s*(?:#\s*)?(?:-\s+)?(?:ref|branch|revision):\s*"?(?:refs/heads/)?(main|wip)"?\s*$`)

// trackedBranchPaths are the files `make set-gitops-rev` moves. Other files
// may name main on purpose (an upstream repo's GitRepository).
var trackedBranchPaths = []string{
	"envs/local/flux-system/flux-instance.yaml",
	"apps/apps/flux-system/automation-podinfo.yaml",
	"apps/apps/tenant-demo/sync.yaml",
}

// branchPin is one setting: where it is and the branch it names.
type branchPin struct {
	file   string
	line   int
	branch string
}

func (p branchPin) String() string {
	return fmt.Sprintf("%s:%d names %s", p.file, p.line, p.branch)
}

// branchPinsIn returns the Tracked Branch settings in one file's content.
func branchPinsIn(file, content string) []branchPin {
	pins := []branchPin{}
	for i, line := range strings.Split(content, "\n") {
		if match := branchPinLine.FindStringSubmatch(line); match != nil {
			pins = append(pins, branchPin{file: file, line: i + 1, branch: match[1]})
		}
	}
	return pins
}

// pinsNotNaming returns the settings, across files, that name another branch than branch.
func pinsNotNaming(branch string, files map[string]string) []string {
	stray := []string{}
	for file, content := range files {
		for _, pin := range branchPinsIn(file, content) {
			if pin.branch != branch {
				stray = append(stray, pin.String())
			}
		}
	}
	sort.Strings(stray)
	return stray
}

// checkedBranch is the branch the settings must name: a PR's target in CI,
// the pushed branch in CI, else the checkout's branch.
func checkedBranch(getenv func(string) string, gitBranch func() (string, error)) (string, error) {
	for _, name := range []string{"GITHUB_BASE_REF", "GITHUB_REF_NAME"} {
		if value := getenv(name); value != "" {
			return value, nil
		}
	}
	return gitBranch()
}

func currentGitBranch() (string, error) {
	out, err := exec.Command("git", "rev-parse", "--abbrev-ref", "HEAD").Output()
	if err != nil {
		return "", fmt.Errorf("git rev-parse: %w", err)
	}
	return strings.TrimSpace(string(out)), nil
}

// trackedBranchFiles reads trackedBranchPaths under root, keyed by path.
func trackedBranchFiles(root string) (map[string]string, error) {
	files := map[string]string{}
	for _, path := range trackedBranchPaths {
		content, err := os.ReadFile(filepath.Join(root, path))
		if err != nil {
			return nil, err
		}
		files[path] = string(content)
	}
	return files, nil
}
