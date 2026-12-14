# Preparar o host Windows com GPU

Este procedimento pressupõe que você já possui acesso autorizado a uma máquina Windows com GPU. O GitHub não fornece essa máquina.

## 1. Requisitos

- Windows 10 ou 11 de 64 bits.
- GPU com driver atualizado e codificação de vídeo por hardware.
- Git e conexão de rede.
- Acesso de administrador local para instalar o Sunshine.
- Um GitHub Actions self-hosted runner registrado neste repositório.

## 2. Registrar o runner

1. Abra o repositório e entre em **Settings → Actions → Runners**.
2. Escolha **New self-hosted runner → Windows → x64**.
3. Siga as instruções exibidas pelo próprio GitHub na máquina Windows.
4. Durante a configuração, adicione as labels: `gpu` (mantenha também `self-hosted`, `windows` e `x64`).
5. Deixe o runner online enquanto executar o workflow.

O token de registro é temporário e privado. Use-o somente no terminal da própria máquina, seguindo a página oficial do GitHub. Nunca o envie no chat nem o grave em arquivos do repositório.

## 3. Executar a preparação

No repositório, abra **Actions → Prepare Windows GPU host → Run workflow**. O workflow:

- verifica se o Windows detecta um adaptador de vídeo;
- verifica se o winget está disponível;
- instala Sunshine se ainda não estiver instalado.

O workflow não cria uma VM, não instala drivers proprietários da GPU e não configura credenciais de acesso remoto.

## 4. Finalizar localmente

1. Abra Sunshine na máquina Windows.
2. Defina uma senha administrativa forte.
3. Confira se o driver da GPU oferece codificação de vídeo por hardware.
4. No Android, abra Moonlight e faça o pareamento usando o código mostrado pelo aplicativo.
5. Para acessar de fora da rede local, use uma VPN privada confiável. Não exponha portas administrativas nem RDP diretamente à internet.

## 5. Diagnóstico

Se o workflow ficar aguardando, confirme que o runner está online e tem as quatro labels exigidas. Se falhar em `winget`, atualize o App Installer da Microsoft e execute novamente. Se a GPU não aparecer, instale o driver oficial fornecido pelo fabricante da máquina/GPU.

**Importante:** um runner conectado executa código do repositório na máquina. Mantenha este repositório sob seu controle, não execute workflows de terceiros e desligue/remova o runner quando não precisar mais dele.
