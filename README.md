<p align="center">
  <img src="docs/logo.svg" width="120" alt="Vértice" />
</p>
<h1 align="center">Vértice</h1>
<p align="center">
  <a href="https://github.com/Lucaszki/vertice/actions/workflows/ci.yml?query=branch%3Amain"><img src="https://github.com/Lucaszki/vertice/actions/workflows/ci.yml/badge.svg?branch=main&amp;event=push" alt="CI" /></a>
  <a href="https://www.gnu.org/licenses/agpl-3.0"><img src="https://img.shields.io/badge/License-AGPL--3.0-blue.svg" alt="License: AGPL-3.0" /></a>
</p>

<h3 align="center">Suas finanças, no seu servidor.</h3>

<p align="center">
O Vértice é um gerenciador financeiro pessoal open source e auto-hospedado. Ele roda na sua própria infraestrutura e reúne contas, cartões, investimentos, orçamentos e metas em um só lugar, sem entregar seus dados a terceiros.
</p>

## Começando

**Linux e macOS** (usa Docker ou Podman; instala o Docker se nenhum estiver presente):

```bash
curl -fsSL https://raw.githubusercontent.com/Lucaszki/vertice/main/install.sh | bash
```

Rodar o mesmo comando de novo, na mesma pasta, atualiza a instalação mantendo o `.env` e os dados.

**Windows:** instale o [Docker Desktop](https://www.docker.com/products/docker-desktop/) e rode:

```bash
git clone https://github.com/Lucaszki/vertice.git
cd vertice
cp .env.example .env
docker compose up --build
```

Abra [http://localhost:3000](http://localhost:3000) e crie sua conta.

## Funcionalidades

- Várias contas com saldo corrente, cartões de crédito com faturas, empréstimos e financiamentos
- Transações com busca, filtros, parcelamentos, transferências e exportação CSV
- Importação de arquivos (OFX, QIF, CAMT, CSV) e leitura de extratos em PDF e recibos com IA
- Regras de categorização automática, recorrências, orçamentos e metas
- Patrimônio e investimentos com rentabilidade comparada a índices (incluindo Tesouro Direto e CDI)
- Relatórios: patrimônio líquido, receitas x despesas, fluxo de caixa e previsão
- Multimoeda com conversão automática de câmbio
- Vários usuários com espaços de trabalho, papéis e painel de administração
- Passkeys, autenticação em dois fatores (TOTP) e login único via OIDC
- Sincronização bancária opcional (Pluggy, Enable Banking, SimpleFIN)
- Assistentes de IA opcionais sobre os seus dados, com o provedor que você escolher (inclusive Ollama local)
- Temas claro e escuro, interface em português e em vários outros idiomas

## Recursos opcionais

Tudo além do núcleo vem desligado, é ativado por uma única variável no `.env` e não custa nada enquanto está desligado. Todas as opções estão documentadas em [`.env.example`](.env.example):

- **Sincronização bancária**: Pluggy (bancos brasileiros), Enable Banking (bancos europeus PSD2) e SimpleFIN. As credenciais também podem ser definidas em **Administração → Conexões bancárias** ([detalhes](docs/provider-settings.md)).
- **Câmbio**: um app id do [Open Exchange Rates](https://openexchangerates.org/) em `OPENEXCHANGERATES_APP_ID` ativa a conversão automática.
- **E-mail**: com `EMAIL_ENABLED` e um servidor SMTP (ou `EMAIL_PROVIDER=resend`), a tela de login oferece recuperação de senha.
- **Armazenamento de anexos**: disco local por padrão, ou um bucket S3 compatível com `STORAGE_PROVIDER=s3`.
- **Assistentes de IA**: `AGENTS_ENABLED=true` libera agentes com ferramentas sobre seus dados, base de conhecimento, rotinas agendadas e servidores MCP.
- **Plugins**: `PLUGINS_ENABLED=true` permite instalar plugins a partir de um catálogo configurado em `PLUGINS_INDEX_URL`.

## Kubernetes

Há um Helm chart em [`charts/vertice`](charts/vertice/README.md).

## Desenvolvimento

Veja [CONTRIBUTING.md](CONTRIBUTING.md) para preparar o ambiente. As regras da arquitetura estão em [`AGENTS.md`](AGENTS.md) e as decisões registradas em [`docs/adr/`](docs/adr/README.md).

## Licença

Distribuído sob a [GNU Affero General Public License v3.0](LICENSE). Você pode usar, modificar e distribuir este software, mas qualquer versão modificada, inclusive quando oferecida como serviço pela rede, também precisa ter o código-fonte disponibilizado sob a AGPL-3.0. Veja também [NOTICE](NOTICE).
