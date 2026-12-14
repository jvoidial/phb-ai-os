# Security Policy

## Reporting a Vulnerability
Please report security issues to: master.jacobgrainger@gmail.com, or use GitHub
private vulnerability reporting:

https://github.com/jvoidial/phb-ai-os/security/advisories/new

Do not open a public issue for a suspected vulnerability.

## Supported Versions
All versions are supported with security updates.

## Secrets
No credentials belong in this repository. Use environment variables or GitHub
Actions secrets. If a credential is committed, revoke or rotate it first, then
remove it from the working tree.

## Automation scripts
The GCS helper scripts execute local Python modules with `subprocess` and an
argument list. They do not use a shell, so command text cannot inject shell
syntax.

## Security Measures
- All contracts are verified on BaseScan.
- Ownership is renounced.
- Liquidity is active.
- Scammer addresses are blocked.
