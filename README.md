# Infinite-Firepower — EN / PT-BR localization

[Localization / Localização](LOCALIZATION.md)

## Credits / Créditos

### English

- Original project: [LightBlueCube/Infinite-Firepower](https://github.com/LightBlueCube/Infinite-Firepower)
- Original revision: 95a4c1cec2a375f7ba9343bb96ae8d18fd31adf0 (branch main).
- Original authors, maintainers, and upstream contributors retain their credit. See the original README, copyright notices, [LICENSE](LICENSE), and Git history for individual attribution.
- English and Brazilian Portuguese localization: Major Boss (willrauber7-ai), with translation assistance, code-localization implementation, and static review by Dory (OpenAI ChatGPT).
- This is an independent translated branch, not an official release or endorsement by the upstream maintainers. No original license or copyright notice has been replaced. Runtime testing of modified scripts in Titanfall 2 remains pending.

### Português brasileiro

- Projeto original: [LightBlueCube/Infinite-Firepower](https://github.com/LightBlueCube/Infinite-Firepower)
- Revisão original: 95a4c1cec2a375f7ba9343bb96ae8d18fd31adf0 (branch main).
- Os autores, mantenedores e contribuidores originais mantêm seus créditos. Consulte o README original, os avisos de copyright, a [licença](LICENSE) e o histórico Git para atribuição individual.
- Localização em inglês e português brasileiro: Major Boss (willrauber7-ai), com assistência de tradução, implementação da localização e revisão estática pela Dory (ChatGPT da OpenAI).
- Esta é uma branch traduzida independente, não uma versão oficial nem endossada pelos mantenedores originais. As licenças e avisos originais não foram substituídos. O teste dos scripts modificados em partida real de Titanfall 2 permanece pendente.

### Additional upstream attribution / Atribuição adicional

- Original KeyValues comments credit scripts from DB's Super.Mixed.Game; the original attribution is retained in the translated comments / Comentários originais de KeyValues creditam scripts do Super.Mixed.Game de DB e essa atribuição foi preservada nos comentários traduzidos.
- Other sources and individual contributors are acknowledged in the original source comments and Git history; no authorship of borrowed code is claimed by this localization / Demais fontes e contribuidores constam dos comentários originais e do histórico Git; esta localização não reivindica autoria do código reaproveitado.

[Full attribution record / Registro completo de créditos](LOCALIZATION_CREDITS.md)

---

<!-- Localized from the original LightBlueCube documentation; source and history preserved. -->

# English


For an introduction to this mod, see [here](https://lightbluecube.github.io/ifpdocs/).

## Information for developers

Modified Titan weapons are in /weapons.

Modified Pilot weapons are in /modify_weapons.

Titan and Pilot replacements are in /modify.

Killstreak rewards and their GUI are in /killstreak.

Common plugins are in /tcputil. Some have dependencies; most dependencies are in /tcputil/shared.

> <strong><font color="#dc3545">Warning!</font></strong> Some files define global structs or global variables. These definitions must appear before the files that use them in the JSON load order; otherwise the compiler will report undefined.

Configure which features to enable in tcp_loadedinits.gnut. All are enabled by default.

## Extensions and plugins for this mod

https://github.com/LightBlueCube/ifp-tempfix

Allows nessie-tempfix and IFP to run together without crashing. Please use the nessie-tempfix linked below.

Requirements:

https://github.com/LightBlueCube/MixedGame/tree/nessie-tempfix

https://github.com/LightBlueCube/Infinite-Firepower

Conflicts:

https://github.com/LightBlueCube/ifp-fdpack

----

https://github.com/LightBlueCube/ifp-rotation

A PvP 5v5 game mode, mainly made for other poor souls to play. Few play it, but I think it's pretty fun.

Requirements:

https://github.com/LightBlueCube/ifp-tempfix

https://github.com/LightBlueCube/MixedGame/tree/nessie-tempfix

https://github.com/LightBlueCube/Infinite-Firepower


Conflicts:

https://github.com/LightBlueCube/ifp-stable

https://github.com/LightBlueCube/ifp-fdpack

----

https://github.com/LightBlueCube/ifp-stable

The original PvP game mode, now abandoned. Basically a very simple gameplay pack that allows IFP to work, with the advantage of server stability.

Requirements:

https://github.com/LightBlueCube/Infinite-Firepower

Conflicts:

https://github.com/LightBlueCube/ifp-rotation

https://github.com/LightBlueCube/ifp-fdpack

----

https://github.com/LightBlueCube/ifp-fdpack

Adds IFP features to Frontier Defense and extends Aegis upgrades for IFP Titans. It cannot be used with any other extension because it makes too many breaking changes.

Requirements:

https://github.com/LightBlueCube/Northstar.FD

https://github.com/LightBlueCube/Infinite-Firepower


Conflicts:

https://github.com/LightBlueCube/ifp-rotation

https://github.com/LightBlueCube/ifp-stable

https://github.com/LightBlueCube/ifp-tempfix

https://github.com/LightBlueCube/MixedGame/tree/nessie-tempfix


# Português (Brasil)


Para uma introdução a este mod, consulte [aqui](https://lightbluecube.github.io/ifpdocs/).

## Informações para desenvolvedores

As armas modificadas dos Titãs estão em /weapons.

As armas modificadas dos Pilotos estão em /modify_weapons.

As substituições de Titãs e Pilotos estão em /modify.

As recompensas por sequência de abates e sua interface estão em /killstreak.

Os plugins comuns estão em /tcputil. Alguns têm dependências; a maioria delas está em /tcputil/shared.

> <strong><font color="#dc3545">Atenção!</font></strong> Alguns arquivos definem structs ou variáveis globais. As definições devem aparecer antes dos arquivos que as usam na ordem de carregamento do JSON; caso contrário, o compilador reportará undefined.

Configure quais recursos ativar em tcp_loadedinits.gnut. Todos estão habilitados por padrão.

## Extensões e plugins deste mod

https://github.com/LightBlueCube/ifp-tempfix

Permite que nessie-tempfix e IFP funcionem juntos sem travar. Use o nessie-tempfix indicado abaixo.

Dependências:

https://github.com/LightBlueCube/MixedGame/tree/nessie-tempfix

https://github.com/LightBlueCube/Infinite-Firepower

Conflitos:

https://github.com/LightBlueCube/ifp-fdpack

----

https://github.com/LightBlueCube/ifp-rotation

Modo de jogo PvP 5v5, feito principalmente para outros pobres coitados jogarem. Pouca gente joga, mas acho bem divertido.

Dependências:

https://github.com/LightBlueCube/ifp-tempfix

https://github.com/LightBlueCube/MixedGame/tree/nessie-tempfix

https://github.com/LightBlueCube/Infinite-Firepower


Conflitos:

https://github.com/LightBlueCube/ifp-stable

https://github.com/LightBlueCube/ifp-fdpack

----

https://github.com/LightBlueCube/ifp-stable

O modo de jogo PvP original, agora abandonado. Basicamente, um pacote de jogabilidade muito simples que permite o funcionamento do IFP, com a vantagem da estabilidade do servidor.

Dependências:

https://github.com/LightBlueCube/Infinite-Firepower

Conflitos:

https://github.com/LightBlueCube/ifp-rotation

https://github.com/LightBlueCube/ifp-fdpack

----

https://github.com/LightBlueCube/ifp-fdpack

Adiciona recursos do IFP à Defesa da Fronteira e amplia as melhorias Aegis para os Titãs do IFP. Não pode ser usado junto com outras extensões porque faz diversas alterações incompatíveis.

Dependências:

https://github.com/LightBlueCube/Northstar.FD

https://github.com/LightBlueCube/Infinite-Firepower


Conflitos:

https://github.com/LightBlueCube/ifp-rotation

https://github.com/LightBlueCube/ifp-stable

https://github.com/LightBlueCube/ifp-tempfix

https://github.com/LightBlueCube/MixedGame/tree/nessie-tempfix
