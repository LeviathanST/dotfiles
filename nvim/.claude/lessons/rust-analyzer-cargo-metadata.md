## Rust Analyzer "Failed to read Cargo metadata" with \`--lockfile-path\`

Symptom:
rust-analyzer shows "Failed to read Cargo metadata" notification. LSP log shows \`cargo metadata\` exited with \`error: unexpected argument '--lockfile-path' found\`. The mason-installed standalone rust-analyzer is used instead of the system/toolchain one.

Cause:
Mason installed a standalone \`rust-analyzer\` (0.3.2727-standalone) that is incompatible with the system cargo version. The standalone version tries to pass \`--lockfile-path\` to \`cargo metadata\`, which the system cargo does not support.

Fix:
Remove the incompatible mason rust-analyzer package so the system-provided rust-analyzer (from rustup toolchain) is used instead.

\`\`\`bash
rm -rf ~/.local/share/nvim/mason/packages/rust-analyzer
rm -f ~/.local/share/nvim/mason/bin/rust-analyzer
\`\`\`

Evidence:
- Before: LSP log showed rust-analyzer 0.3.2727-standalone with repeated cargo metadata failures
- After: LSP log shows rust-analyzer 1.99.0-nightly with zero cargo metadata errors
