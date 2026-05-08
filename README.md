# Web Server Misconfiguration Lab (Apache, Nginx, OpenLiteSpeed)

A Vagrant + Ansible lab environment that demonstrates common and critical web server misconfigurations across three servers. The environment supports switching between a vulnerable (`baseline`) state and a secured (`hardened`) state using a single Ansible tag.

## Table of Contents
* [Getting Started](#getting-started)
* [Scenario Reference](#scenario-reference)
* [Operations](#operations)
* [Snapshots](#snapshots)

---

## Getting Started

### Requirements
1. **VirtualBox** — hypervisor for the VMs
2. **Vagrant** — VM lifecycle management
3. **Ansible** — configuration automation (`ansible-playbook` must be available on the host, or Vagrant will invoke it via its built-in provisioner)

### Setup
1. Clone or download this repository.
2. Open a terminal in the project root.
3. Start the vulnerable baseline environment:

```bash
# Windows (PowerShell)
$env:VAGRANT_ANSIBLE_TAGS="baseline"
vagrant up
```

```bash
# Linux / macOS
VAGRANT_ANSIBLE_TAGS="baseline" vagrant up
```

---

## Scenario Reference

Each server implements the shared vulnerability catalogue (G1–G9) in a platform-specific way.

### 1. Apache (vm-apache: 192.168.56.10)
| ID | Scenario | Baseline (Vulnerable) | Hardened (Secured) |
|---|---|---|---|
| **A1/G1** | **Banner Info** | `ServerTokens Full`, `ServerSignature On` — OS version exposed in headers. | `ServerTokens Prod`, `ServerSignature Off`. |
| **G4** | **HTTPS & HSTS** | HTTPS enabled (self-signed), no HSTS. | HTTPS enabled with **HSTS** (`Strict-Transport-Security`). |
| **A3/G2** | **Directory Listing** | `Options Indexes` — directory contents visible. | `Options -Indexes` disabled. |
| **G9-A** | **Sensitive Files** | `.git/config` and `.env` publicly accessible. | Access removed or blocked. |
| **M1-A** | **Status Page** | `/server-status` publicly accessible (mod_status). | Restricted to localhost (127.0.0.1). |
| **G3** | **HTTP Methods** | `TRACE` method enabled — XST attack risk. | `TraceEnable Off`. |
| **A5/G8** | **.htaccess Override** | `AllowOverride All` — users can override server config. | `AllowOverride None`. |
| **G6** | **Logging** | Logs written to `/var/www/html/access_debug.log` — publicly accessible. | Logs in `/var/log/apache2/`, not reachable from the web. |
| **A7** | **WAF** | ModSecurity installed but passive (`DetectionOnly`). | `SecRuleEngine On` — active enforcement. |

### 2. Nginx (vm-nginx: 192.168.56.11)
| ID | Scenario | Baseline (Vulnerable) | Hardened (Secured) |
|---|---|---|---|
| **N1/G1** | **Server Tokens** | `server_tokens on` — Nginx version disclosed. | `server_tokens off`. |
| **G4** | **HTTPS & HSTS** | HTTPS enabled (self-signed), no HSTS. | HTTPS enabled, HSTS intentionally omitted — demonstrates incomplete hardening. |
| **N2/G2** | **Autoindex** | `autoindex on` — directory listing enabled. | `autoindex off`. |
| **G9-B** | **Sensitive Files** | `backup_2025.sql` publicly accessible. | File removed. |
| **M1-B** | **Stub Status** | `/nginx_status` publicly accessible. | Restricted to localhost. |
| **N5/G3** | **Methods & Limits** | No method restrictions, no buffer limits. | Only GET/POST/HEAD allowed, buffer limits set. |
| **N4/G4** | **Security Headers** | `X-Frame-Options` set without `always` — not applied on error responses. | `always` added, HSTS and CSP included. |
| **G6** | **Sensitive Logging** | Log format includes cookies — session hijacking risk. | Standard `combined` format, no sensitive fields. |

### 3. OpenLiteSpeed (vm-ols: 192.168.56.12)
| ID | Scenario | Baseline (Vulnerable) | Hardened (Secured) |
|---|---|---|---|
| **O1/G1** | **WebAdmin Exposure** | Admin panel on port 7080 accessible from any IP (`*`). | Bound to `127.0.0.1` only. |
| **HTTPS** | **Transport Security** | HTTP only (port 80) — demonstrates absence of encryption. | HTTP only (port 80) — unchanged, intentional demo. |
| **O2** | **Admin Password** | Weak password `123456`. | Strong generated password saved to `/root/`. |
| **G9-C** | **Sensitive Files** | `info.php` publicly accessible — PHP info leak. | File removed. |
| **O4/G2** | **Example vHosts** | Directory indexing enabled, example pages present. | Indexing disabled, example pages removed. |

---

## Operations

### 1. Start (Baseline)
```bash
# Boots VMs and applies vulnerable configurations
VAGRANT_ANSIBLE_TAGS="baseline" vagrant up
```

### 2. Verify (Manual or Scanner)
Run scanners (Nmap, Nikto, etc.) against `192.168.56.10`, `.11`, `.12`.

### 3. Apply Hardening
```bash
# Re-provisions running VMs with the hardened configuration
VAGRANT_ANSIBLE_TAGS="hardened" vagrant provision
```
*`vagrant provision` runs Ansible again on already-running machines.*

### 4. Stop
```bash
vagrant halt
```

### 5. Destroy
```bash
vagrant destroy -f
```

---

## Snapshots

Use `vagrant snapshot` to switch between states instantly without re-provisioning.

### Save the baseline state
After the initial `vagrant up` (baseline):
```bash
vagrant snapshot save baseline-state
```

### Apply hardening and save
```bash
VAGRANT_ANSIBLE_TAGS="hardened" vagrant provision
vagrant snapshot save hardened-state
```

### Restore baseline
```bash
vagrant snapshot restore baseline-state
# VMs restart into the exact pre-hardening state
```
