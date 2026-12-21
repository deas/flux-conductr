# flux-conductr stays its own repo, not a Flux flavor of argocd-conductr

`argocd-conductr` was converted from this repo, and its Flux spike
(experiments 05) asks whether Flux should come back as an `envs/kind-flux`
bootstrap flavor there. We keep a separate sibling instead: Flux and Argo CD
differ at the root (multi-source Helm values, bootstrap, UI, promotion with
Flagger and image automation versus Kargo), and one repo would pull both
towards the lowest common denominator. "Close" means a shared language
(`CONTEXT.md`: Baseline, Core Component, Experiment), the same Baseline check
in shape, and Shared Components pinned to the same versions, not shared code.
