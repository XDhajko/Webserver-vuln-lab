# Projekt: Miskonfigurácie Webových Serverov (Apache, Nginx, OpenLiteSpeed)

Tento projekt demonštruje bežné a kritické zraniteľnosti v konfigurácii troch najpopulárnejších webových serverov. Poskytuje automatizované prostredie na prepínanie medzi zraniteľným stavom (`baseline`) a zabezpečeným stavom (`hardened`).

## Obsah
* [Ako spustiť projekt lokálne](#ako-spustiť-projekt-lokálne)
* [Zoznam Scenárov (Baseline vs Hardened)](#zoznam-scenárov)
* [Spustenie a ovládanie](#spustenie-a-ovládanie)
* [Snapshoty a Obnova](#snapshoty-a-obnova)

---

## Ako spustiť projekt lokálne

### Požiadavky
Pred spustením sa uistite, že máte nainštalované:
1. **VirtualBox** (Hypervízor pre VM)
2. **Vagrant** (Nástroj na správu VM prostredí)
3. **Ansible** (Automatizácia konfigurácie - ak bežíte na Windows, Vagrant to zvyčajne rieši v rámci VM alebo cez WSL, tento setup predpokladá, že `ansible-playbook` je dostupný, alebo ho spúšťa Vagrant provisioner).

### Inštalácia
1. Naklonujte alebo stiahnite tento repozitár.
2. Otvorte terminál v koreňovom priečinku projektu.
3. Spustite zraniteľné (Baseline) prostredie:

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

## Zoznam Scenárov

Scenáre sú rozdelené podľa webového servera, pričom každý z nich implementuje spoločné zraniteľnosti (G1-G9) špecifickým spôsobom pre danú technológiu.

### 1. Apache (vm-apache: 192.168.56.10)
| ID | Scenár | Baseline (Zraniteľné) | Hardened (Zabezpečené) |
|---|---|---|---|
| **A1/G1** | **Banner Info** | `ServerTokens Full`, `ServerSignature On` (OS verzia v hlavičkách). | `ServerTokens Prod`, `ServerSignature Off`. |
| **G4** | **HTTPS & HSTS** | HTTPS povolené (Self-signed), bez HSTS. | HTTPS povolené, **HSTS Zapnuté** (`Strict-Transport-Security`). |
| **A3/G2** | **Directory Listing** | `Options Indexes` povolené (vidno zoznam súborov). | `Options -Indexes` zakázané. |
| **G9-A** | **Sensitive Files** | Verejne dostupný `.git/config` priečinok a `.env`. | Odstránený alebo blokovaný prístup. |
| **M1-A** | **Status Page** | Verejne dostupný `/server-status` (mod_status). | Povolené iba pre localhost (127.0.0.1). |
| **G3** | **HTTP Methods** | Povolená metóda `TRACE` (riziko XST útokov). | `TraceEnable Off`. |
| **A5/G8** | **.htaccess Override** | `AllowOverride All` (možná zmena configu užívateľom). | `AllowOverride None` (zvyšuje výkon a bezpečnosť). |
| **G6** | **Logging** | Logy v `/var/www/html/access_debug.log` (verejne dostupné!). | Logy v `/var/log/apache2/`, nedostupné z webu. |
| **A7** | **WAF** | ModSecurity nainštalovaný ale vypnutý (`DetectionOnly`). | `SecRuleEngine On` (aktívna ochrana). |

### 2. Nginx (vm-nginx: 192.168.56.11)
| ID | Scenár | Baseline (Zraniteľné) | Hardened (Zabezpečené) |
|---|---|---|---|
| **N1/G1** | **Server Tokens** | `server_tokens on` (prezrádza verziu Nginx). | `server_tokens off`. |
| **G4** | **HTTPS & HSTS** | HTTPS povolené (Self-signed), bez HSTS. | HTTPS povolené, **HSTS Vypnuté** (Ukážka neúplného hardeningu). |
| **N2/G2** | **Autoindex** | `autoindex on` (vypisuje obsah adresára). | `autoindex off`. |
| **G9-B** | **Sensitive Files** | Verejne dostupná záloha databázy `backup_2025.sql`. | Súbor odstránený. |
| **M1-B** | **Stub Status** | Verejne dostupný `/nginx_status` (metriky). | Povolené iba pre localhost. |
| **N5/G3** | **Methods & Limits** | Žiadne limity, povolené všetky metódy. | Povolené iba GET/POST/HEAD, limity bufferov nastavené. |
| **N4/G4** | **Security Headers** | `X-Frame-Options` pridané bez `always` (chybné pri 404/500). | `always` parameter, pridané HSTS, CSP. |
| **G6** | **Sensitive Logging** | Log formát obsahuje Cookies (session hijacking riziko). | Štandardný `combined` formát bez citlivých dát. |

### 3. OpenLiteSpeed (vm-ols: 192.168.56.12)
| ID | Scenár | Baseline (Zraniteľné) | Hardened (Zabezpečené) |
|---|---|---|---|
| **O1/G1** | **WebAdmin Exposure** | Admin panel na port 7080 prístupný z akejkoľvek IP `*`. | Admin panel viazaný len na `127.0.0.1` (localhost). |
| **HTTPS**| **Transport Security** | **Iba HTTP** (Port 80). | **Iba HTTP** (Port 80) - Ukážka absencie šifrovania. |
| **O2** | **Admin Password** | Slabé heslo '123456'. | Vygenerované silné heslo uložené v `/root/`. |
| **G9-C** | **Sensitive Files** | Verejne dostupný `info.php` (PHP Info leak). | Súbor odstránený. |
| **O4/G2** | **Example vHosts** | Povolené indexovanie, prítomné example stránky. | Vypnuté indexovanie, odstránené example stránky. |

---

## Spustenie a ovládanie

### 1. Štart prostredia (Baseline)
```bash
# Naštartuje VM a aplikuje zraniteľné konfigurácie
VAGRANT_ANSIBLE_TAGS="baseline" vagrant up
```

### 2. Overenie stavu (Manuálne alebo Skenerom)
Tu by ste spustili vaše skenery (Nmap, Nikto) voči IP adresám 192.168.56.10/11/12.

### 3. Aplikácia Hardeningu (Fix)
```bash
# Preprovizuje VM s tagom 'hardened', čím opraví chyby
VAGRANT_ANSIBLE_TAGS="hardened" vagrant provision
```
*Poznámka: `vagrant provision` spustí Ansible znova na už bežiacich strojoch.*

### 4. Zastavenie prostredia
```bash
vagrant halt
```

### 5. Úplné zmazanie
```bash
vagrant destroy -f
```

---

## Snapshoty a Obnova

Pre rýchle prepínanie medzi stavmi bez nutnosti reinštalácie môžete využiť `vagrant snapshot`.

### Uloženie Baseline stavu
Po prvom `vagrant up` (baseline):
```bash
vagrant snapshot save baseline-state
```

### Aplikácia Hardened a uloženie
```bash
VAGRANT_ANSIBLE_TAGS="hardened" vagrant provision
vagrant snapshot save hardened-state
```

### Rýchly návrat
Ak sa chcete vrátiť k zraniteľnej verzii pre opätovné testovanie exploitation nástrojov:
```bash
vagrant snapshot restore baseline-state
# (VM sa reštartujú do presného stavu pred hardeningom)
```
