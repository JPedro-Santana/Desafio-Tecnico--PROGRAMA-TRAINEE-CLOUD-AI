# Trainee DevOps API

API simples em Python/Flask para health check, containerizada com Docker e preparada para CI/CD no GitLab Self-Hosted com deploy simulado em AWS ECS.

## Como rodar localmente

Com Python:

```bash
python -m venv .venv
source .venv/bin/activate
pip install -r requirements.txt
python app.py
```

No Windows PowerShell, ative o ambiente com:

```powershell
.\.venv\Scripts\Activate.ps1
```

Depois acesse:

```bash
curl http://localhost:5000/
curl http://localhost:5000/health
```

Com Docker:

```bash
docker build -f docker/Dockerfile -t trainee-devops-api .
docker run --rm -p 5000:5000 trainee-devops-api
```

Com Docker Compose:

```bash
docker compose -f docker/docker-compose.yml up --build
```

## Pipeline CI/CD

O arquivo `.gitlab-ci.yml` define as stages abaixo:

- `lint`: usa `ruff check .` para validar qualidade e estilo do código Python. O job falha se houver erro de lint.
- `test`: executa `pytest -q` para rodar os testes unitários. O job falha se algum teste quebrar.
- `build`: constrói a imagem Docker e faz push para o GitLab Container Registry usando `CI_REGISTRY_IMAGE`, `CI_COMMIT_SHORT_SHA`, `CI_REGISTRY_USER` e `CI_REGISTRY_PASSWORD`.
- `security`: executa SAST com Bandit no código Python. Está com `allow_failure: true` para não bloquear a entrega inicial, mas sinalizar risco.
- `deploy`: simula o deploy no ECS imprimindo os comandos que seriam executados. Roda apenas na branch `main`.

Também há cache de dependências Python em `.cache/pip` para acelerar os jobs de lint e teste.

Para rodar a validação localmente:

```bash
pip install -r requirements-dev.txt
ruff check .
pytest -q
bandit -r app.py -s B104
```

## Decisões técnicas

- Usei `python:3.12-slim` para manter a imagem enxuta sem adicionar complexidade do Alpine em dependências Python.
- O `Dockerfile` usa multi-stage build para separar instalação de dependências do runtime final.
- Separei dependências de runtime (`requirements.txt`) das dependências de desenvolvimento (`requirements-dev.txt`) para não levar ferramentas de teste/lint para a imagem final.
- No Bandit, ignorei o alerta `B104` porque a aplicação precisa escutar em `0.0.0.0` dentro do container para receber tráfego externo.
- A aplicação roda com usuário não-root (`appuser`) para reduzir privilégios no container.
- Mantive a porta `5000`, que é a porta configurada no Flask.
- O healthcheck usa apenas biblioteca padrão do Python, evitando instalar `curl` ou `wget` na imagem final.
- O pipeline usa variáveis nativas do GitLab CI para login, tag e push no Container Registry.
- O deploy foi mantido como simulação porque o desafio não fornece VPC, subnets, load balancer, cluster real ou credenciais AWS.

## Bônus incluídos

- `docker-compose.yml` para execução local.
- Cache de dependências Python no GitLab CI.
- Stage de security scan/SAST com Bandit.
- Script `scripts/healthcheck.sh`.
- Terraform básico em `terraform/` com cluster ECS, task definition, log group e role de execução.

## Uso de IA durante o desafio

Usei Codex para acelerar a criação dos artefatos de DevOps e revisar boas práticas. Prompts úteis:

- "Crie um Dockerfile seguro para uma API Flask simples com usuário não-root e healthcheck."
- "Monte um pipeline GitLab CI com lint, pytest, build/push para registry e deploy simulado em ECS."
- "Explique decisões técnicas para um desafio trainee DevOps usando Docker, GitLab CI e AWS ECS."

A IA ajudou a lembrar variáveis padrão do GitLab CI, estruturar o README e sugerir práticas como usuário não-root, cache e healthcheck.

O que exigiu revisão: ajustar versões de imagens, manter o deploy como simulação coerente com o escopo e garantir que o healthcheck não dependesse de pacotes extras dentro da imagem.
