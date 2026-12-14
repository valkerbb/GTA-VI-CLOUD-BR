# GTA VI CLOUD BR

Painel e documentação para acessar um computador Windows com GPU pela rede, usando Android.

## Estado atual

- [x] Painel web inicial
- [x] Guia Android com Moonlight
- [x] Guia de preparação do Windows com Sunshine
- [x] Publicação automática do painel pelo GitHub Pages
- [ ] Servidor Windows com GPU provisionado
- [ ] Endereço do servidor configurado
- [ ] Teste real de streaming concluído

> **Importante:** este repositório não cria uma GPU na nuvem. GitHub Pages hospeda somente o painel estático, e GitHub Actions não é um servidor persistente para jogos. Para jogar por streaming, é necessário contratar ou possuir um Windows com GPU compatível e configurar o Sunshine nele. Não coloque senhas, tokens ou chaves privadas neste repositório.

## Como funciona

1. Um provedor de nuvem ou computador próprio executa Windows e possui GPU compatível.
2. O Sunshine é instalado nesse Windows.
3. O Moonlight é instalado no Android e pareado com o Sunshine.
4. O painel deste projeto guarda apenas o endereço informado no navegador e mostra as etapas de conexão.

## Publicar o painel

Em **Settings → Pages**, selecione **GitHub Actions** como origem. O workflow `.github/workflows/pages.yml` publica o conteúdo de `site/` quando houver atualização na branch `main`.

## Documentação

- [Configurar o Android](docs/android-moonlight.md)
- [Preparar o Windows com GPU](docs/windows-sunshine.md)

## Sobre o GTA VI

O projeto não inclui o jogo, arquivos de instalação ou cópias não autorizadas. A compatibilidade depende de uma versão oficial para PC e dos requisitos publicados pela desenvolvedora. O painel pode ser usado para testar o streaming com outros jogos compatíveis enquanto isso.
