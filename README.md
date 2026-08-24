# Minimum Viable Dataspace — DPP Demo

Eclipse EDC / DCP-Demo mit Battery-DPP-Assets, Credential-Policies und Data Dashboard.

---

## 1. Was ihr bekommt

| Komponente | Rolle |
|---|---|
| **Provider** | Hostet die DPP-Assets (Controlplane + Dataplane + Identity Hub) |
| **Consumer** | Käufer nur mit Membership |
| **Manufacturer** | Käufer mit Membership + Legitimate Interest (+ Market Surveillance VC) |
| **Refurbisher** | Käufer mit Membership + Legitimate Interest |
| **Shared Authority** | Catalog Server, Dataspace Issuer, Dataspace Protocol (DSP) |
| **Data Dashboard** | Web-UI für Catalog / Assets / Policies / Contracts / Transfer |
| **dpp-static** | Serviert Beispiel-JSON für HttpData-Assets |

**Zugriff von außen:** `http://127.0.0.1/<participant>/…` (Ingress auf Port 80).

---

## 2. Voraussetzungen

| Tool | Zweck |
|---|---|
| Docker | Runtime-Images |
| KinD | lokaler Kubernetes-Cluster |
| kubectl | Cluster-Steuerung |
| Terraform | Deployment |
| JDK 17+ | `./gradlew` Build |
| newman | Seed / Postman CLI (`npm i -g newman`) |
| jq, curl, bash | Seed-Skripte |
| Postman (optional) | manuelle Requests |
| Git | Repo klonen |

Empfohlen: Linux/WSL oder eine Linux-VM. Auf Windows nativ die Bash-Skripte unter WSL starten.

---

## 3. Installation

Aus dem **Repo-Root**:

```bash
chmod +x scripts/*.sh
./scripts/install-dpp.sh
```

Ablauf: Images bauen → KinD-Cluster → Images laden → Ingress → Terraform → Seed.

Nur erneut seeden (Cluster läuft schon):

```bash
./scripts/seed-dpp.sh
```

Optional:

```bash
CLUSTER_NAME=mvd SKIP_BUILD=1 ./scripts/install-dpp.sh    # Images schon da
CLUSTER_NAME=mvd SKIP_CLUSTER=1 ./scripts/install-dpp.sh  # Cluster schon da
```

Standard: Clustername `mvd`, Namespace `mvd`.  


---

## 4. Nach dem Start — URLs

| Was | URL |
|---|---|
| **Data Dashboard** | http://127.0.0.1/dashboard/ |
| Consumer Management API | http://127.0.0.1/consumer/cp/api/management |
| Provider Management API | http://127.0.0.1/provider-qna/cp/api/management |
| Manufacturer Management API | http://127.0.0.1/manufacturer/cp/api/management |
| Refurbisher Management API | http://127.0.0.1/refurbisher/cp/api/management |
| API-Key | `password` (Header `x-api-key`) |

---

## 5. Policies, VCs, Contract Definitions

### Verifiable Credentials

| Participant | Membership | Legitimate Interest | Market Surveillance |
|---|---|---|---|
| Consumer | ja | — | — |
| Provider | ja | ja | — |
| Manufacturer | ja | ja | ja |
| Refurbisher | ja | ja | — |

### Policy Definitions

| Policy-ID | Constraint |
|---|---|
| `require-membership` | `MembershipCredential = active` |
| `require-legitimateinterest` | `LegitimateInterestCredential = active` |
| `require-marketsurveillance` | `MarketSurveillanceCredential = active` (vorbereitet, keinem Asset zugeordnet) |

### Contract Definitions → Beispiel-Assets

| ContractDef | Asset | Access Policy | Contract Policy |
|---|---|---|---|
| `membership-only-def` | `beispiel-dpp-oeffentlich` | Membership | Membership |
| `membership-and-li-def` | `beispiel-dpp-voll` | Membership | Legitimate Interest |

- **Access Policy** = sichtbar im Catalog  
- **Contract Policy** = nötig für Negotiation  

Demo-Erwartung:

- **öffentlich:** Consumer & Manufacturer → Negotiation OK  
- **voll:** Consumer scheitert (kein LI), Manufacturer OK  

Eigene Assets: auf **Provider (QnA)** anlegen + Policy + Contract Definition.

---

## 6. Data Dashboard

1. http://127.0.0.1/dashboard/  
2. Connector wählen (Consumer / Manufacturer / Refurbisher / Provider)  
3. **Catalog** → Dropdown **Provider (QnA)**  
4. Negotiation  
5. **Contracts** → **HttpData-PULL**  
6. Nach `STARTED` → Download  

Hinweise:

- Immer **HttpData-PULL** für Browser-Download.  
- Federated Catalog im Dashboard ist **aus** — Catalog über Provider-Dropdown.  
- DSP für Negotiate: `.../api/dsp/2025-1`.

---

## 7. Postman

- Collection: `deployment/postman/MVD.postman_collection.json`  
- Environment: `deployment/postman/MVD K8S.postman_environment.json`  

| Folder | Zweck |
|---|---|
| **Seed** | Assets, Policies, ContractDefs auf provider-qna |
| **DPP Demo Flow** | Catalog → Negotiate → Asset-Update |


---

## 8. Wichtige Pfade

| Pfad | Inhalt |
|---|---|
| `scripts/install-dpp.sh` | Installation |
| `scripts/seed-dpp.sh` | Seed |
| `seed-k8s.sh` | IdentityHub + Seed-Folder |
| `deployment/` | Terraform, Ingress, Dashboard |
| `deployment/assets/dpp/` | Battery-Passport JSONs |
| `deployment/assets/credentials/k8s/` | VCs |
| `deployment/assets/dashboard/` | Dashboard-Config |
| `deployment/postman/` | Collection + Environments |
| `extensions/dcp-impl/` | Policy-Evaluation |