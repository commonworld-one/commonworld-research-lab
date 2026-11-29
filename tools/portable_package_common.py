"""Shared path and privacy checks for Portable Study Packages."""

from __future__ import annotations

import re
from pathlib import PurePosixPath


BLOCKED_COMPONENTS = {
    ".codex",
    ".env",
    ".git",
    ".local-only",
    "chat-transcripts",
    "credentials",
    "logs",
    "private",
    "run-logs",
    "secrets",
    "transcripts",
}

BLOCKED_SUFFIXES = (".key", ".keystore", ".pem", ".p12", ".pfx")

SENSITIVE_PATTERNS = {
    "mac_or_linux_home_path": re.compile(
        rb"/(?:Users|home)/[^\s\"'<>]+", re.IGNORECASE
    ),
    "mac_private_path": re.compile(
        rb"/private/(?:tmp|var)/[^\s\"'<>]+", re.IGNORECASE
    ),
    "mac_temp_path": re.compile(rb"/var/folders/[^\s\"'<>]+", re.IGNORECASE),
    "windows_user_path": re.compile(
        rb"\b[A-Z]:\\(?:Users|Documents and Settings)\\[^\s\"'<>]+",
        re.IGNORECASE,
    ),
    "loopback_endpoint": re.compile(
        rb"https?://(?:localhost|127\.0\.0\.1|0\.0\.0\.0)(?::[0-9]+)?",
        re.IGNORECASE,
    ),
    "private_key_header": re.compile(
        rb"-----BEGIN (?:RSA |EC |OPENSSH )?PRIVATE KEY-----", re.IGNORECASE
    ),
    "labeled_evm_private_key": re.compile(
        rb"(?:private[_ -]?key|wallet[_ -]?private[_ -]?key)"
        rb"[\"']?\s*[:=]\s*[\"']?(?:0x)?[a-f0-9]{64}\b",
        re.IGNORECASE,
    ),
    "labeled_credential": re.compile(
        rb"(?:api[_ -]?key|access[_ -]?token|secret|password)"
        rb"[\"']?\s*[:=]\s*[\"']?[A-Za-z0-9/+=_-]{16,}",
        re.IGNORECASE,
    ),
    "labeled_seed_phrase": re.compile(
        rb"(?:seed[_ -]?phrase|mnemonic)[\"']?\s*[:=]\s*"
        rb"[\"'][^\"']{20,}[\"']",
        re.IGNORECASE,
    ),
    "github_token": re.compile(rb"gh[pousr]_[A-Za-z0-9_]{20,}"),
    "aws_access_key": re.compile(rb"AKIA[0-9A-Z]{16}"),
    "openai_style_token": re.compile(rb"sk-[A-Za-z0-9_-]{20,}"),
    "credentialed_url": re.compile(
        rb"https?://[^\s/:@]+:[^\s/@]+@", re.IGNORECASE
    ),
    "credential_query_parameter": re.compile(
        rb"[?&](?:api[-_]?key|access_token|token|secret)=[^&\s]{8,}",
        re.IGNORECASE,
    ),
}


def parse_relative_path(value: str) -> PurePosixPath:
    """Validate and return a package-relative POSIX path."""
    if not value or "\\" in value:
        raise ValueError("path must be a non-empty POSIX relative path")
    if re.match(r"^[A-Za-z]:", value):
        raise ValueError("drive-qualified paths are not allowed")
    path = PurePosixPath(value)
    if path.is_absolute() or any(part in {"", ".", ".."} for part in path.parts):
        raise ValueError("absolute paths and dot segments are not allowed")
    if path.as_posix() != value:
        raise ValueError("path must use normalized POSIX form")
    lowered = [part.lower() for part in path.parts]
    if any(part in BLOCKED_COMPONENTS or part.startswith(".env.") for part in lowered):
        raise ValueError("path includes a local-only or private directory")
    if any(part.startswith(".") for part in lowered):
        raise ValueError("hidden files and directories are not included by default")
    name = lowered[-1]
    if (
        any(name.endswith(suffix) for suffix in BLOCKED_SUFFIXES)
        or name in {"id_rsa", "id_ed25519", "wallet.json", "keystore.json"}
        or re.search(r"(?:private.?key|seed.?phrase|mnemonic|keystore|credential)", name)
    ):
        raise ValueError("path looks like a local secret or credential file")
    return path


def sensitive_matches(data: bytes) -> list[str]:
    """Return matching rule names without returning matched values."""
    return [name for name, pattern in SENSITIVE_PATTERNS.items() if pattern.search(data)]
