# Sessao de ate 5 horas e salvamento de dados

O workflow `.github/workflows/iniciar-maquina.yml` foi configurado para:

- iniciar um runner Windows hospedado pelo GitHub;
- permanecer em execucao por aproximadamente 4h55, com limite total de 5 horas;
- restaurar a pasta `GTA-CLOUD-DADOS` do artefato da ultima execucao bem-sucedida;
- enviar essa pasta como artefato ao final, com retencao de 90 dias.

## Como preservar arquivos

Os arquivos que precisam passar para a proxima execucao devem estar dentro da pasta `GTA-CLOUD-DADOS` no workspace do runner. O workflow salva essa pasta; ele nao captura automaticamente todo o perfil do Windows, os documentos ou os saves de qualquer jogo.

Depois da execucao, o artefato `gta-cloud-dados` tambem pode ser baixado na pagina da execucao em GitHub Actions.

## Limites importantes

Isto e um runner temporario do GitHub Actions, nao uma VM Windows gamer. Ao fim das cinco horas, o runner e descartado. O workflow nao fornece GPU dedicada, desktop remoto, RDP, Sunshine/Moonlight, endereco de streaming nem disco permanente montado. Portanto, manter o job ativo por cinco horas nao significa que seja possivel abrir e jogar remotamente nessa maquina.

Para uma sessao de cloud gaming real, ainda e necessario conectar o workflow a um provedor que alugue/provisione uma VM Windows com GPU e armazenamento persistente. O GitHub pode automatizar os comandos desse provedor, mas nao fornece esses recursos por conta propria.
