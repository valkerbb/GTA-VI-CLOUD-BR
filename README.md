# GTA VI CLOUD BR

Projeto para preparar um host Windows existente e transmitir jogos para Android usando Sunshine + Moonlight, com Tailscale para rede privada.

## Um unico instalador

O arquivo principal e scripts/instalar-host.ps1. No computador Windows 10/11 x64 que sera o host:

1. Baixe o arquivo pelo botao Raw no GitHub.
2. Abra PowerShell como Administrador.
3. Execute o arquivo baixado. Se o Windows bloquear a execucao, use somente para essa janela: Set-ExecutionPolicy -Scope Process Bypass e execute o arquivo novamente.
4. O script detecta a GPU, instala/verifica Sunshine e Tailscale e tenta abrir os aplicativos.
5. Conclua o login do Tailscale, configure a senha administrativa do Sunshine e pareie o Moonlight no Android.

O script pode ser executado novamente para verificar/reparar a instalacao.

## Limites reais

- Este script configura um Windows que ja existe. Ele nao cria uma VM, nao fornece GPU, nao contrata nuvem e nao consegue rodar no Android/Termux.
- A instalacao de drivers especificos da GPU pode exigir o fabricante e modelo exatos.
- O login do Tailscale e a criacao da senha do Sunshine precisam ser confirmados pelo usuario; o script nao deve armazenar credenciais.
- O streaming so funciona depois que existir um host Windows ligado, com GPU/driver compativeis e rede funcional.
- O projeto nao inclui o GTA VI. A compatibilidade depende de uma versao oficial para PC e dos requisitos publicados pela desenvolvedora.

## Painel

O painel estatico fica em site/ e e publicado pelo GitHub Pages usando .github/workflows/pages.yml. GitHub Pages nao e um servidor de jogos.

## Android

Consulte docs/android-moonlight.md para configurar o Moonlight no telefone.
