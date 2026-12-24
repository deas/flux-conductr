package test

import (
	"fmt"
	"os"
	"path/filepath"
	"regexp"
	"sort"
	"strings"
)

// trackedBranch is the only long-lived branch; every branch and worktree
// carries its settings (ADR 0004).
const trackedBranch = "main"

// A Tracked Branch setting: a ref, branch or revision line naming a branch,
// commented out or not. Substituted values (${...}) are not settings.
var branchPinLine = regexp.MustCompile(`(?m)^\s*(?:#\s*)?(?:-\s+)?(?:ref|branch|revision):\s*"?(?:refs/heads/)?([\w./-]+)"?\s*$`)

// trackedBranchPaths are the files holding Tracked Branch settings. Other
// files may name another branch on purpose (an upstream repo's GitRepository).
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
