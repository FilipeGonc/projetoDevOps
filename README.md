# TechSolutions — Infraestrutura e Entrega Contínua (DevOps)

Projeto da Prática Integradora Final da disciplina **Configuração e Manutenção de Infraestrutura de Software (DevOps)** — Faculdade Nova Roma (Unidade II).

* **Equipe:** Filipe Gonçalves e Gustavo Scalise
* **Professor:** Adilson da Silva
* **Repositório GitHub:** `https://github.com/FilipeGonc/projetoDevOps`
* **Registry Docker Hub:** `docker.io/filipegonc/techsolutions`

---

## 1. Ambiente e Versões Utilizadas

| Componente / Ferramenta | Versão / Especificação |
| :--- | :--- |
| **Sistema Operacional** | Ubuntu 24.04.5 LTS |
| **Arquitetura** | `amd64` (x86_64) |
| **Git** | `2.43.0` |
| **Python** | `3.12.3` |
| **Docker Engine** | `29.9.0` (build `f415da8`) |
| **Docker Compose** | `v5.6.0` |
| **Docker Buildx** | `v0.38.0` |
| **Imagem Base Aplicação** | `nginx:alpine` |
| **Imagem Banco de Dados** | `mysql:8.4` |
| **Imagem Gerenciador BD** | `phpmyadmin:5-apache` |
| **Imagem Observabilidade** | `prom/prometheus:latest` e `grafana/grafana:latest` |

---

## 2. Arquitetura de Ambientes e Portas

Todos os serviços publicados na VM utilizam mapeamento restrito à interface local (`127.0.0.1`):

| Ambiente | Projeto Compose | Arquivo Compose | Serviços e Portas (VM) |
| :--- | :--- | :--- | :--- |
| **DEV** | `techsolutions-dev` | `compose.yaml` | `app` (`127.0.0.1:8080`), `phpmyadmin` (`127.0.0.1:8081`), `db` (rede interna `3306`) |
| **HML** | `techsolutions-hml` | `compose.deploy.yaml` | `app` (`127.0.0.1:8090`) — consome imagem pronta por *digest* |
| **PROD (simulada)** | `techsolutions-prod` | `compose.deploy.yaml` | `app` (`127.0.0.1:8092`) — consome imagem pronta por *digest* |
| **Observabilidade** | `techsolutions-monitor` | `monitor/compose.monitor.yaml` | `prometheus` (`127.0.0.1:9090`), `grafana` (`127.0.0.1:3000`) |

---

## 3. Rastreabilidade de Versões (Git, Tags e Digests)

| Versão | Tag Docker Hub | Commit Git (SHA) | Digest SHA-256 (`RepoDigests`) | Status |
| :--- | :--- | :--- | :--- | :--- |
| `1.1.0` | `filipegonc/techsolutions:1.1.0` | `f770cd2` | `filipegonc/techsolutions@sha256:fc9537dc0632a7f9771b2790c8b6e9e94c5610c1faa366aece17998e24e674c4` | Base aprovada |
| `2.0.0` | `filipegonc/techsolutions:2.0.0` | `7083889` (`033e8b2`) | `filipegonc/techsolutions@sha256:f820fc948c0c2bd00b3b1865ebb6e2a65fd4bb3a6765a4a54453c3a7f5c5d0b8` | Produção atual |
| `2.1.0` | `filipegonc/techsolutions:lab-falha-2.1.0` | Temporário (lab) | `filipegonc/techsolutions@sha256:48bfb3649af806ad0f28fb9782428aa84f41503238a2abd44289dd86d0c366a3` | Rejeitada (rollback) |

---

## 4. Como Reproduzir o Ambiente do Zero

### 4.1. Clonar o repositório e configurar variáveis e secrets locais

```bash
git clone [https://github.com/FilipeGonc/projetoDevOps.git](https://github.com/FilipeGonc/projetoDevOps.git)
cd projetoDevOps

cp .env.example .env
mkdir -p secrets backups
chmod 700 secrets backups

(
  umask 077
  openssl rand -base64 16 > secrets/mysql_root.txt
  openssl rand -base64 16 > secrets/mysql_password.txt
)
