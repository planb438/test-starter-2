# CloudKanata Lab Kit: a hardened Kubernetes lab, run from Git

A complete, tested lab you can rebuild in about an hour: VMs → kubeadm cluster → hardening → Argo CD →
security policies → labs with PASS/FAIL tests → business app stacks (Wiki.js, Nextcloud, Odoo).
It is the same stack I run myself. Built by Adari Bain (CKS) · https://cloudkanata.ca

```
Ubuntu host (16 GB+ RAM)
└── KVM/libvirt VMs (Terraform: infra/libvirt)     ck-cp1 · ck-w1 · ck-w2
    └── kubeadm cluster (Ansible: ansible/) + Calico, hardened API server, audit log, encryption at rest
        └── Argo CD (clusters/lab) ── watches YOUR Git repo
            ├── platform: Traefik, MetalLB, cert-manager, Kyverno, Sealed Secrets, metrics-server, Falco
            ├── labs/       security labs, each with tests/test.sh
            └── apps/       podinfo demo + Wiki.js / Nextcloud / Odoo stacks (dev / stage / prod overlays)
```

**Start here:** [SETUP.md](SETUP.md) · What's in your kit: [TIERS.md](TIERS.md) · How each piece works: [docs/components.md](docs/components.md)

| Folder | What it is |
|---|---|
| `infra/libvirt` | Terraform for the 3 lab VMs |
| `ansible/` | kubeadm install, node + API server hardening, kube-bench |
| `clusters/lab`, `clusters/gke` | Argo CD "app of apps" for the laptop lab and for GKE |
| `platform/`, `policies/` | Platform add-ons and Kyverno policies |
| `labs/` | Hands-on security labs with PASS/FAIL tests |
| `apps/` | podinfo demo and the business app stacks |
| `infra/aws` | AWS: VPC + EC2 kubeadm cluster, hardening and etcd backup scripts (Terraform) |
| `infra/gcp` | Google Cloud: GKE, network, backup and logging buckets (Terraform) |
| `cks-practice/` | CKS practice modules and mock exam tasks (Advanced kit) |
| `scripts/` | Bootstrap, sealing secrets, snapshots, versions, tests |

## Day to day
| Command | What it does |
|---|---|
| `bash scripts/lab.sh snapshot clean` / `revert clean` | snapshot the VMs, roll back after breaking something |
| `bash scripts/lab.sh stop` / `start` | give the RAM back to your desktop |
| `bash scripts/versions.sh` | live versions of everything |
| `bash scripts/reset-lab.sh` | delete the VMs and start over |

Licence: [LICENSE.md](LICENSE.md). Kits are for your own use and your own client work; please don't share or resell them.
