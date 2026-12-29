package test

import (
	"strings"
	"time"

	. "github.com/onsi/ginkgo/v2"
	. "github.com/onsi/gomega"
	"sigs.k8s.io/controller-runtime/pkg/log"
)

var _ = Describe("Sync Rehearsal", Label("rehearsal"), func() {
	It("applies everything the local cluster's Flux objects deploy the way Flux would sync it from scratch", func(ctx SpecContext) {
		log.SetLogger(GinkgoLogr) // envtest logs through it

		runtimeCRDs, err := readRuntimeCRDs()
		Expect(err).NotTo(HaveOccurred(), "reading %s", runtimeCRDsPath)

		result, err := rehearse(ctx, GinkgoT().TempDir(), GinkgoWriter)
		Expect(err).NotTo(HaveOccurred())

		verdict := EvaluateRehearsal(result, runtimeCRDs)
		AddReportEntry("not checked", strings.Join(verdict.NotChecked, "\n"), ReportEntryVisibilityAlways)
		Expect(verdict.Failures).To(BeEmpty(), "Sync Rehearsal:\n%s", strings.Join(verdict.Failures, "\n"))
	}, SpecTimeout(15*time.Minute))
})
