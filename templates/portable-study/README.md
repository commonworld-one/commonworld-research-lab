# Portable Study Template

This is a small, runnable example for creating a public, reproducible study package. Its CSV data is synthetic and makes no claim about Commonworld or any other network.

1. Replace the example study metadata and protocol with the real study design.
2. Keep signing keys, seed phrases, local RPC credentials, and agent-only files in `.local-only/` or another ignored location outside the public file list.
3. Review `PUBLIC_FILES.txt` and add only files approved for public release.
4. Run `sh run.sh` from this directory and compare the result with `results/reference.json`.
5. Build and validate the ZIP with the repository tools.

The public package includes only the explicit allowlist. The builder rejects known secret-bearing filenames and scans included bytes for common credential and machine-path patterns. Review every resulting package before publishing it.
