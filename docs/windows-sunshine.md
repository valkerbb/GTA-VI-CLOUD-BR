# Instalacao automatica do host Windows

Use o unico instalador: scripts/instalar-host.ps1.

Requisitos: Windows 10/11 x64, permissao de Administrador, conexao com a internet, GPU com driver funcional e Windows Package Manager (winget).

O script:
- verifica o sistema e detecta os adaptadores de video;
- instala/verifica Sunshine;
- instala/verifica Tailscale;
- tenta abrir os dois aplicativos;
- informa as etapas interativas que faltam.

Depois de executar:
1. Entre na sua conta Tailscale no host e no Android.
2. No host, abra https://localhost:47990 e configure a senha do Sunshine.
3. No Moonlight do Android, encontre o host pela rede Tailscale e conclua o pareamento.

O login e a senha sao intencionalmente manuais. Nao compartilhe credenciais, nao as grave no GitHub e nao exponha portas administrativas diretamente na internet.

Importante: o script nao provisiona uma VM nem uma GPU cloud. E necessario que o host Windows exista e permaneça ligado. Drivers de GPU podem precisar de instalacao separada pelo fabricante.
