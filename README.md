# Sua Meta

Aplicativo Flutter com foco inicial em Android e arquitetura preparada para iOS.

## Identidade visual
- Preto profundo, grafite, cinza metálico e branco.
- Interface minimalista, sem roxo.
- Cartões com informações à esquerda e espaço visual à direita.

## Tipos de metas
- **Dinheiro:** valor desejado, valor acumulado e progresso.
- **Item:** objetivo personalizado.
- **Tempo:** acompanhamento de um período.
- **Cronômetro:** registro de tempo decorrido.

## Implementado
- Primeira tela inicial em Flutter.
- Criação das quatro categorias de metas, sem metas de demonstração pré-carregadas.
- Progresso visual; edição e exclusão de metas; registro de valores personalizados em metas financeiras; avanço de dias; conclusão de metas de item; cronômetro com iniciar/pausar e continuidade após reabrir o app.
- Recadinho opcional.
- Persistência local com SharedPreferences: as metas continuam no dispositivo após fechar o app.
- Projeto Neon criado na região AWS São Paulo.
- Neon Auth (Better Auth) provisionado no banco.
- Tabela `public.goals` criada com vínculo à identidade do usuário e campos para imagem, link externo, período e cronômetro.

## Ainda em desenvolvimento
- Telas de cadastro, login e recuperação de acesso.
- API segura hospedada fora do Neon (Neon Functions não atende a região São Paulo), sincronização autenticada entre o app e o banco Neon.
- Backend/API seguro para validar sessões e aplicar autorização por usuário.
- Upload de imagens e leitor de links de produtos.
- Testes em dispositivo Android e geração de APK.

## Executar
Com Flutter instalado:

```bash
flutter pub get
flutter run
```

## Segurança
O aplicativo não deve conectar diretamente ao Postgres nem conter senhas, tokens privados ou chaves de servidor. Toda leitura e gravação remota deve passar por uma API que valide a sessão e limite cada usuário aos próprios registros.
