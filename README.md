# PostgreSQL 18 – Docker Swarm

Servidor PostgreSQL 18 orquestrado com **Docker Swarm**, utilizando **Docker Secrets**, **volumes externos** e configuração de deploy para produção.

---

## Visão geral

Este projeto foi projetado para rodar em ambiente **Docker Swarm**. A configuração atual utiliza:

| Recurso | Descrição |
|---------|-----------|
| **Imagem** | `postgres:18` (Debian) |
| **Secrets** | Senha, usuário e banco lidos via Docker Secrets (`_FILE`) |
| **Volume** | `POSTGRES_18_PGDATA` (volume externo nomeado) |
| **Rede** | `swarm-net` (rede externa overlay) |
| **Deploy** | 1 réplica, atualização rolling com rollback automático em falha |
| **Healthcheck** | `pg_isready` a cada 10s |

> **Nota:** O arquivo `compose/docker-compose.yml` existe para desenvolvimento local, mas **não está configurado** para uso no momento. No futuro, será preparado para rodar com Docker Compose standalone.

---

## Estrutura do projeto

```
pg18/
├── compose/
│   ├── docker-stack.yml      # Stack para Docker Swarm (produção)
│   └── docker-compose.yml    # Compose local (desenvolvimento – não configurado)
├── templates/                # Modelos versionados (valores placeholder)
│   ├── .env
│   └── secrets/
│       ├── POSTGRES_18_PASSWORD
│       ├── POSTGRES_18_USER
│       └── POSTGRES_18_DB
├── values/                   # ⚠️ NÃO versionado – valores reais do ambiente
│   ├── .env
│   └── secrets/
│       ├── POSTGRES_18_PASSWORD
│       ├── POSTGRES_18_USER
│       └── POSTGRES_18_DB
├── scripts/
│   ├── setup.sh              # Gera values/ a partir de templates/
│   ├── secrets.sh            # Cria Docker secrets no Swarm
│   ├── volume.sh             # Cria o volume POSTGRES_18_PGDATA
│   └── validate.sh           # Valida rede, volume e secrets
├── Makefile                  # Comandos de automação
└── README.md
```

---

## Pré-requisitos

- Docker Engine 20.10+
- Docker Swarm inicializado (`docker swarm init` ou `docker swarm join`)
- Rede externa `swarm-net` criada no cluster
- Make instalado

---

## Comandos disponíveis

Execute `make help` para ver todos os comandos:

```
  ╔══════════════════════════════════════════════════════════════════╗
  ║                POSTGRESQL SWARM MANAGEMENT                       ║
  ╚══════════════════════════════════════════════════════════════════╝

  📋  SETUP
  ────────────────────────────────────────────────────────────────────
    make setup              Generate values/.env and values/secrets from templates
    make volume             Create Docker volume POSTGRES_18_PGDATA
    make secrets            Create Docker secrets from values/secrets

  🚀  DEPLOY
  ────────────────────────────────────────────────────────────────────
    make deploy             Deploy PostgreSQL stack to Swarm
    make remove             Remove PostgreSQL stack from Swarm
    make status             Show stack status
    make logs               Show PostgreSQL logs
    make pull               Pull latest images
    make validate           Validate network, volume, and secrets
```

---

## Fluxo de deploy

### 1. Gerar arquivos de configuração

```bash
make setup
```

Copia os templates para a pasta `values/`. Edite os arquivos gerados com os valores reais do seu ambiente:

- `values/.env` – variáveis de ambiente auxiliares
- `values/secrets/POSTGRES_18_PASSWORD` – senha do superusuário
- `values/secrets/POSTGRES_18_USER` – nome do superusuário
- `values/secrets/POSTGRES_18_DB` – nome do banco padrão

### 2. Criar o volume

```bash
make volume
```

Cria o volume Docker `POSTGRES_18_PGDATA` (se ainda não existir).

### 3. Criar os secrets no Swarm

```bash
make secrets
```

Lê os arquivos em `values/secrets/` e cria os Docker secrets no cluster.

### 4. Validar a infraestrutura

```bash
make validate
```

Verifica se a rede `swarm-net`, o volume `POSTGRES_18_PGDATA` e os três secrets existem no Swarm.

### 5. Deploy da stack

```bash
make deploy
```

Faz o deploy da stack `pg18` usando `compose/docker-stack.yml`.

### 6. Verificar o status

```bash
make status   # lista as tarefas da stack
make logs     # acompanha os logs do PostgreSQL
```

---

## Remoção

```bash
make remove   # remove a stack pg18 do Swarm
```

> **Atenção:** O volume `POSTGRES_18_PGDATA` e os secrets **não são removidos** automaticamente. Para removê-los manualmente:
>
> ```bash
> docker volume rm POSTGRES_18_PGDATA
> docker secret rm POSTGRES_18_PASSWORD POSTGRES_18_USER POSTGRES_18_DB
> ```

---

## Atualização de imagem

```bash
make pull    # baixa a imagem mais recente
make deploy  # redeploy com rolling update (configurado no stack)
```

A configuração de `update_config` garante:
- **parallelism: 1** – atualiza um container por vez
- **delay: 10s** – aguarda entre atualizações
- **failure_action: rollback** – reverte automaticamente em caso de falha

---

## Docker Compose (desenvolvimento local)

O arquivo `compose/docker-compose.yml` existe para uso futuro em desenvolvimento local. **Atualmente não está configurado** para uso com o mesmo fluxo de secrets e volumes do Swarm.

Quando for utilizado, ele rodará com:
- Bind-mount local (`./data`)
- Variáveis de ambiente via `.env`
- Rede bridge (`pgnet`)
- Adminer para interface web

---

## Múltiplas instâncias

Para rodar mais de uma instância de PostgreSQL no mesmo cluster, crie uma nova stack com nomes distintos:

- `POSTGRES_19_PASSWORD`, `POSTGRES_19_USER`, `POSTGRES_19_DB`
- `POSTGRES_19_PGDATA`
- Stack name diferente (ex.: `pg19`)

---

## Segurança

- **Nunca versionar** a pasta `values/` – ela contém senhas e dados sensíveis
- Os Docker secrets são montados apenas em `/run/secrets/` dentro do container
- A imagem oficial do PostgreSQL lê os secrets via variáveis `_FILE`
- A rede `swarm-net` é externa e isolada do host
