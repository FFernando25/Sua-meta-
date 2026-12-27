# Sua Meta

Aplicativo Android para organizar objetivos pessoais e acompanhar o progresso de cada conquista. O projeto começa com Flutter e será preparado para suportar iOS futuramente.

## Identidade visual
- Preto profundo, grafite, cinza metálico e branco.
- Interface minimalista, elegante e acessível.
- Cartões com informações à esquerda e área de imagem à direita.

## Tipos de metas
- **Dinheiro:** valor desejado, valor acumulado e progresso.
- **Item:** objetivo personalizado.
- **Tempo:** acompanhamento de um período.
- **Cronômetro:** registro de tempo decorrido.

## Estado atual
Primeira base visual e interativa em Flutter. Esta versão inicial mantém dados apenas em memória; eles são reiniciados ao fechar o app.

## Próximas etapas
1. Refinar criação, edição e imagens das metas.
2. Adicionar persistência local.
3. Implementar autenticação e API segura.
4. Conectar ao Neon por meio do backend. O app nunca deve acessar o banco diretamente.
5. Criar o leitor de links com revisão manual dos dados encontrados.

## Executar
Com Flutter instalado:

```bash
flutter pub get
flutter run
```

## Segurança
Não coloque senhas, tokens, strings de conexão ou chaves privadas no aplicativo nem no repositório.
