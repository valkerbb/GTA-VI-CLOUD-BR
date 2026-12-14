# GTA VI CLOUD BR

Painel e documentação para acessar um computador Windows com GPU pela rede, usando Android.

## Estado atual

- [x] Painel web inicial
- [x] Guia Android com Moonlight
- [x] Guia de preparação do Windows com Sunshine
- [x] Publicação automática do painel pelo GitHub Pages
- [x] Script de verificação de GPU e instalação do Sunshine
- [x] Workflow manual para preparar um host Windows com GPU
- [ ] Máquina Windows com GPU provisionada e runner conectado
- [ ] Endereço do servidor configurado
- [ ] Teste real de streaming concluído

> **Limite importante:** o workflow novo não cria uma VM nem fornece GPU. Ele executa apenas em um computador Windows que já exista e tenha um GitHub Actions self-hosted runner registrado com as labels `self-hosted`, `windows`, `x64` e `gpu`. GitHub-hosted runners comuns não atendem a esse requisito de GPU dedicada e persistente. Não coloque senhas, tokens ou chaves privadas no repositório.

## Como funciona

1. Um provedor de nuvem ou computador próprio executa Windows e possui GPU compatível.
2. O host Windows registra um self-hosted runner neste repositório, com as labels exigidas pelo workflow.
3. Em **Actions → Prepare Windows GPU host → Run workflow**, execute a preparação.
4. O script verifica o adaptador de vídeo e instala Sunshine usando winget.
5. Abra Sunshine localmente, defina uma senha administrativa forte e pareie o Moonlight no Android.
6. Use uma VPN privada para acesso remoto. Não exponha a interface administrativa do Sunshine diretamente à internet.

## Publicar o painel

Em **Settings → Pages**, selecione **GitHub Actions** como origem. O workflow `.github/workflows/pages.yml` publica o conteúdo de `site/` quando houver atualização na branch `main`.

## Documentação

- [Configurar o Android](docs/android-moonlight.md)
- [Preparar o Windows com GPU](docs/windows-sunshine.md)
- [Preparar um host Windows com runner](docs/windows-gpu-runner.md)

## Sobre o GTA VI

O projeto não inclui o jogo, arquivos de instalação ou cópias não autorizadas. A compatibilidade depende de uma versão oficial para PC e dos requisitos publicados pela desenvolvedora. O painel pode ser usado para testar o streaming com outros jogos compatíveis enquanto isso.
