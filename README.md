# Minhas Finanças

App pessoal de finanças que funciona no celular como um aplicativo. Ele fica hospedado no GitHub Pages e os dados ficam no Supabase.

## Como funciona

- `index.html`: o app inteiro.
- `config.js`: endereço e chave pública do projeto Supabase.
- `manifest.webmanifest`, `sw.js` e os ícones: permitem instalar o app na tela inicial.
- `schema.sql` e `seguranca.sql`: cria as tabelas e as regras de segurança. Cada usuário só vê os próprios dados.

Os dados não ficam neste repositório. A chave do `config.js` é pública por natureza: sem e-mail e senha, ela não dá acesso a nada.

## Instalar no iPhone

1. Abra o endereço do app no **Safari**.
2. Toque em **Compartilhar** e depois em **Adicionar à Tela de Início**.
3. Abra pelo ícone. O app ocupa a tela inteira, sem a barra do navegador.

No Android, abra no Chrome e toque em **Instalar app**.

## Atualizar o app

Envie a nova versão do `index.html` para o repositório. O GitHub Pages publica em cerca de 1 minuto. No celular, feche o app e abra de novo duas vezes para carregar a versão nova.
