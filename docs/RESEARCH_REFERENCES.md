# Research References — CardHub

Pesquisas para Truco Gaudério e arte de baralho espanhol. **Somente referência**, salvo indicação em `ASSET_LICENSES.md`.

| Nome | Origem | Finalidade | Licença / nota | Uso no projeto |
| --- | --- | --- | --- | --- |
| Como jogar Truco Gaudério | https://blog.megajogos.com.br/como-jogar-truco-gauderio-aprenda-tudo-sobre-a-versao-sulista-do-jogo/ | Regras gerais, manilhas, envido/flor | Conteúdo editorial — só referência | Referência de regras |
| Regras iniciantes MegaJogos | https://blog.megajogos.com.br/como-jogar-truco-gauderio-regras-e-dicas-para-iniciantes/ | Ordem de cartas, truco 2/3/4 | Editorial — só referência | Referência de regras |
| Truco Gaudério site | https://trucogauderio.com.br/ | Cultura gaúcha / pontuação 12–24 | Site comercial — só referência | Referência de tom |
| Wikipedia Truco | https://pt.wikipedia.org/wiki/Truco | Contexto variantes | CC BY-SA (texto wiki) | Referência |
| Spanish playing cards SVG | https://github.com/gjenkins20/spanish-playing-cards-svg | Layout (posição/escala/orientação/espaçamento) → coords relativas | CC BY-SA 3.0 | **Referência técnica de composição; nenhum asset incorporado ao produto final.** Manifesto: `references/spanish_svg_layout/layout_manifest.json` (ranks 8/9 ignorados no Truco Gaudério). Clone upstream gitignored; SVGs fora do build. |
| Basquetteur Wikimedia | Wikimedia Commons — Spanish playing cards | Arte original dos SVGs acima (Inkscape path-trace) | CC BY-SA 3.0 | Idem — só origem histórica; sem embedding |
| SVGCards (francês) | https://github.com/saulspatz/SVGCards | Exemplo de cartas vetoriais | Public domain | Referência de processo |
| Godot Card FX (Binbun) | https://binbun3d.itch.io/godot-card-fx | Shaders de brilho/foil | CC0 (free pack) | Referência; **não baixado nesta fase** |
| simplecards Godot | https://github.com/twdoor/simplecards | Flip / animações | MIT | Referência de UX |
| Perspective TextureRect shader | GodotShaders (miniponti) | Flip 3D em 2D | Ver página do shader | Referência futura |

## Jogatina

Usado **apenas** como referência visual geral (clareza, densidade ilustrativa). **Nada** foi copiado: molduras, personagens, verso, logo ou composição.

## Layout SVG → redesenhos futuros

Para cada carta Gaudério (exceto 8/9): coords em `references/spanish_svg_layout/layout_manifest.json` como guia invisível quando confiáveis; para **bastos/paus** preferir `reference_crops/bastos_*` (picos SVG ruidosos). Regenerar carta **inteira** por IA no estilo CardHub. Não copiar nem colar o SVG.

## Decisão artística CardHub

Baralho final 40/40 em `assets/cards/gauderio/final/{ouros,copas,espadas,paus}/`.
