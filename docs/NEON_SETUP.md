# Neon — ambiente do Sua Meta

Este documento registra apenas identificadores e URLs públicas de configuração. Não coloque aqui senhas, tokens, chaves privadas ou strings de conexão.

## Projeto
- Projeto Neon: `sua-meta`
- Project ID: `morning-cake-12180530`
- Região: `aws-sa-east-1` (São Paulo)
- Branch principal: `main`
- Branch ID: `br-lively-base-b6oeh9o6`
- Banco: `sua_meta`

## Autenticação
- Provedor: Managed Better Auth
- Nome da aplicação: Sua Meta
- Base URL: `https://ep-weathered-rain-b6b9zc4h.neonauth.c-2.sa-east-1.aws.neon.tech/sua_meta/auth`
- JWKS URL: `https://ep-weathered-rain-b6b9zc4h.neonauth.c-2.sa-east-1.aws.neon.tech/sua_meta/auth/.well-known/jwks.json`
- Cadastro por e-mail e senha está habilitado no serviço.

## Banco
A tabela `public.goals` foi criada e relaciona cada meta a `neon_auth."user"(id)` com exclusão em cascata. Ela guarda categoria, valores, recado, URLs opcionais de imagem e link, período, segundos de cronômetro e estado de conclusão.

## Limite de implantação
A região São Paulo é adequada para manter o banco próximo dos usuários brasileiros, mas Neon Functions não está disponível nessa região atualmente. Portanto, a API do aplicativo ainda não foi implantada. A API deve ficar em um serviço compatível, validar a sessão de Better Auth em cada requisição e sempre filtrar as metas pelo usuário autenticado.

## Segurança obrigatória
- O Flutter não recebe `DATABASE_URL`, senha do Postgres nem chave de servidor.
- Nunca confiar em `user_id` enviado pelo aplicativo: a API deriva a identidade do token/sessão validada.
- Todas as consultas de metas filtram pelo usuário autenticado.
- Validar tamanho, formato e limites de cada campo no servidor.
- Não registrar tokens, senhas ou dados privados em logs.
