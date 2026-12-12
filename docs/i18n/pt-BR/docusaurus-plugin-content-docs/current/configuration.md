---
sidebar_position: 4
title: Configuração
---

# Configuração

Tudo o que muda de uma instalação para outra fica no arquivo **`.env`**, junto do código (servidor próprio) ou em `/opt/kaladrius/.env` (Google Cloud). Ele tem senhas: deixe-o legível só pelo root (`chmod 600`) e nunca o coloque no Git.

Depois de alterar, reinicie: `kaladrius up -d` (os containers com configuração alterada são recriados).

## Django

| Variável | Padrão | O que faz |
|---|---|---|
| `DJANGO_SECRET_KEY` | **obrigatória** | Assina sessões e tokens. Um valor aleatório longo; trocá-lo desconecta todo mundo |
| `DJANGO_DEBUG` | `0` | `1` mostra os detalhes dos erros. **Nunca `1` num servidor** |
| `DJANGO_ALLOWED_HOSTS` | `localhost,127.0.0.1` | Domínios a que o sistema responde, separados por vírgula |
| `DJANGO_CSRF_TRUSTED_ORIGINS` | vazio | Os mesmos domínios com `https://`, separados por vírgula |
| `DJANGO_SECURE` | `0` | `1` liga as proteções de HTTPS: redireciona para HTTPS, cookies seguros, HSTS de um ano. Use `1` num servidor |
| `DJANGO_REVERSE_PROXY` | `0` | `1` quando atrás do Caddy (ou outro proxy): pega o IP do visitante do `X-Forwarded-For`, para a auditoria e o bloqueio de login |
| `DJANGO_DEMO` | desligado | Só no servidor da demonstração pública: liga o reinício diário da demonstração (decisão 086). Nunca no servidor de uma clínica |
| `DJANGO_BACKUP_MONITORED` | ligado quando `DJANGO_DEBUG=0` | Avisa os superusuários quando nenhum backup foi registrado nas últimas 26 horas |
| `DJANGO_HEALTH_MONITORED` | ligado quando `DJANGO_DEBUG=0` | Avisa os superusuários quando a coleta da saúde do servidor para ou um recurso fica crítico. Use `0` fora da instalação do Google Cloud |
| `DJANGO_HEALTH_DIR` | `/health` | Pasta, dentro do container, com as amostras de saúde |
| `DJANGO_EMAIL_HOST` | vazio | Servidor SMTP para a recuperação de senha por e-mail; vazio: sem recuperação, o administrador define senhas novas |
| `DJANGO_EMAIL_PORT` | `587` | Porta do SMTP |
| `DJANGO_EMAIL_USER` / `DJANGO_EMAIL_PASSWORD` | vazio | Login do SMTP |
| `DJANGO_EMAIL_TLS` | `1` | STARTTLS na conexão SMTP |
| `DJANGO_EMAIL_SSL` | `0` | SSL desde o início (porta 465) em vez de STARTTLS. Com o Gmail: `smtp.gmail.com`, porta `587`, o endereço do Gmail como usuário e uma [senha de app](https://myaccount.google.com/apppasswords) (exige a verificação em duas etapas na conta Google; cerca de 500 e-mails por dia) |
| `DJANGO_EMAIL_FROM` | o usuário do SMTP | Remetente dos e-mails |
| `DJANGO_DOCS_URL` | `https://kaladrius-docs.facchini.eti.br` | Este site de documentação. O menu **Ajuda** abre o site no idioma do usuário |

Antes da decisão 149 estas cinco variáveis tinham nomes em português (`DJANGO_PROXY_REVERSO`, `DJANGO_DEMONSTRACAO`, `DJANGO_BACKUP_MONITORADO`, `DJANGO_SAUDE_MONITORADA`, `DJANGO_SAUDE_DIR`); as quatro primeiras ainda são lidas quando a nova não está definida.

## Banco de dados

| Variável | Padrão | O que faz |
|---|---|---|
| `POSTGRES_DB` | `kaladrius` | Nome do banco |
| `POSTGRES_USER` | `kaladrius` | Usuário do banco |
| `POSTGRES_PASSWORD` | vazio | Senha do banco. Use uma forte |
| `POSTGRES_HOST` | `localhost` | `db` com o Docker Compose |
| `POSTGRES_PORT` | `5432` | |

O container do banco cria o banco e o usuário com esses valores na primeira vez que sobe. Mudá-los depois não altera um banco que já existe.

## Primeiro administrador

Usadas só pelo `python manage.py create_admin`, que não faz nada se o usuário já existir.

| Variável | Padrão | O que faz |
|---|---|---|
| `DJANGO_ADMIN_USERNAME` | `admin` | Nome de usuário do superusuário |
| `DJANGO_ADMIN_PASSWORD` | **exigida pelo comando** | Senha do superusuário |
| `DJANGO_ADMIN_EMAIL` | vazio | E-mail do superusuário |

Depois do primeiro acesso, você pode tirar o `DJANGO_ADMIN_PASSWORD` do arquivo.

## Produção

| Variável | Padrão | O que faz |
|---|---|---|
| `SITE_HOSTNAME` | **obrigatória** | Domínio(s) que o Caddy atende e para os quais obtém o certificado HTTPS, separados por vírgula, ex.: `clinica.exemplo.com.br, www.clinica.exemplo.com.br` |
| `APP_IMAGE` | `kaladrius:latest` (a imagem montada à mão) | Imagem Docker do app, ex.: `ghcr.io/facchini-miguel/kaladrius:X.Y.Z` para uma versão publicada. Os scripts do servidor a definem sozinhos |
| `GOOGLE_CLOUD_PROJECT` | o projeto da própria VM (servidor de metadados) | Só na instalação no Google Cloud: o projeto cujo Artifact Registry guarda as imagens |

## Só para desenvolvimento

| Variável | O que faz |
|---|---|
| `DJANGO_SEED_PASSWORD` | Senha dos usuários fictícios criados pelo `seed_sample_data`. **Nunca** rode esse comando num servidor com dados reais: todos os usuários fictícios têm essa mesma senha |

## Configurações fixas

Ficam em `config/settings.py` e valem para todas as instalações:

- **Fuso horário** `America/Sao_Paulo` e **idioma padrão** português (cada usuário pode trocar para inglês ou espanhol).
- **Sessões** terminam depois de 30 minutos sem uso e quando o navegador fecha.
- **Bloqueio de login:** 5 senhas erradas para o mesmo usuário a partir do mesmo endereço bloqueiam por 1 hora; 20 entradas erradas de um endereço, seja qual for o usuário, bloqueiam esse endereço por 1 hora.
- **Envio de arquivos** até 6 MB (o maior é um extrato bancário OFX), limitado pelo Caddy.
