# CLOUD GAMING BR

Projeto para preparar um computador Windows autorizado para jogar remotamente pelo Android usando Sunshine + Moonlight.

## Um único workflow

No GitHub: **Actions → CLOUD GAMING BR → Run workflow**.

- O botão manual executa a instalação no computador Windows conectado como runner auto-hospedado.
- Um push na branch `main` publica o painel estático no GitHub Pages.
- O workflow não usa runner hospedado do GitHub para fingir que existe um PC gamer permanente.

## Requisito indispensável

É necessário um PC/VM Windows 10 ou 11 x64 que você controla, com GPU compatível, internet e o runner auto-hospedado do GitHub instalado. O runner precisa estar executando na sessão interativa do Windows para que a captura da tela funcione. Não instale como serviço se precisar capturar a área de trabalho.

GitHub Actions hospedado é temporário e não oferece GPU dedicada garantida. Este projeto não cria uma VM nem fornece hardware.

## O que o botão instala

- Sunshine (servidor de streaming).
- Tailscale (rede privada para conectar o Android ao host).
- SuperTuxKart e SuperTux (jogos gratuitos e de código aberto via WinGet).

O script registra o resultado de cada instalação. Se algum pacote falhar, isso aparece no log; não declara instalação concluída sem verificar.

## Downloads oficiais dos jogos

- SuperTuxKart: https://supertuxkart.net/Download
- SuperTux: https://www.supertux.org/download

O WinGet instala pacotes com identificadores exatos e valida os instaladores conforme os metadados do repositório. Não use sites de repack ou cópias não oficiais.

## Depois da instalação

1. Faça login no Tailscale no Windows.
2. Abra Sunshine em https://localhost:47990 e conclua a configuração inicial.
3. Instale Moonlight no Android: https://play.google.com/store/apps/details?id=com.limelight
4. Conecte o Android à mesma rede Tailscale.
5. No Moonlight, adicione o IP Tailscale do Windows e faça o pareamento exibido pelo Sunshine.

## Segurança

- Não coloque senha, token ou chave Tailscale no código do repositório.
- Se configurar `TS_AUTHKEY` como secret, use uma chave temporária/efêmera e restrita. Sem esse secret, o login no Tailscale será manual.
- Não abra RDP ou Sunshine diretamente para a internet. Use a rede privada.
- Jogos comerciais não são incluídos; instale-os somente por lojas oficiais usando suas próprias contas/licenças.

## Limitações

O painel não cria hardware, não oferece GPU e não mantém o PC ligado. Disponibilidade, desempenho e latência dependem do computador Windows, da GPU e da conexão de internet.
