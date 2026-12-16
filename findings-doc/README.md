# Portuguese Playtest Findings

Exploratory translation and layout review of the local `feature/localization`
build, played in Brazilian Portuguese.

## Next pt-BR playthrough

Record the build commit, locale, keys pressed and visible console text at each
step. A passing automated test alone does not close a playtest report.

1. **Custom slogan loses its final letter (typed-input test pending).** The
   campaign base screen and exports of 01–03/fev/2073 retain the full
   `Liberdade em todas as frentes` with the final `s`; no loss was observed
   there. Still run the disposable-game test: enter
   `Liberdade em todas as frentes` using the base's S option, save and reopen,
   and compare with a newspaper quotation. Keep custom text exactly as typed.
2. **Site and conversation prompts** — verified in game on `3fd808a0`
   (Parque Gelbart, LA, 01/fev/2073): district/site selection showed
   `Para onde o Esquadrão vai?`, speaker selection showed `Qual Liberal vai
   falar?`, and target selection showed `A quem?`, with localized headers and
   target rows. No English prompt was observed.
3. **Blank screen after recruitment** — not reproduced on `3fd808a0` with
   `B` across seven meetings (01→02/fev/2073), nor on `36ec1a9e` with `D` on
   the final meeting (02→03/fev/2073): both returned directly to the next
   meeting or the base. The original report remains open for the older build
   cause; if it recurs, capture the console text and display before pressing
   another key.

The 2026-12-15 pt-BR replay also resolved and verified three layout/grammar
tickets in game on `36ec1a9e`: base upgrade labels (`lcsna-pgz`), recruitment
meeting headers (`lcsna-des`) and stolen vehicle color agreement
(`lcsna-4tf`). Details are in `play-log.md`.

## Sessions

- Dates: 2026-07-18 through 2026-07-26
- Build source: local repository
- Locale: `pt_BR`
- Focus: untranslated text, mistranslations, context errors, clipping,
  wrapping, alignment, and unclear controls
- Initial constraint: findings and evidence only. The user later authorized
  fixes, so resolved findings now include regression tests and implementation
  notes.
- Latest replay: 2026-07-26 headless Portuguese verification on
  `feature/localization`; it resolved PT-025–PT-035 and the replay details are
  recorded in `play-log.md`.
- Latest bounded route: 2026-08-24 strict-headless Portuguese Strategy 61 r3
  replay, recorded in `play-log.md`; it reached a durable May 1 checkpoint with
  no natural victory, game-over, or new ticket.
- Latest campaign replay: 2026-12-15 resumed campaign `7524786` in pt-BR on
  builds `3fd808a0` and `36ec1a9e`, 01–03/fev/2073; recorded in `play-log.md`.

## Lightweight agent method

The playtest uses a hybrid observation/action loop:

1. Prefer semantic keyboard actions for inexpensive, deterministic
   interaction with the turn-based game.
2. Capture screenshots at each materially different screen for visual review.
3. Compare the visible Portuguese against its gameplay context, not only
   against isolated catalog entries.
4. Record state and reproduction steps so findings are verifiable.
5. Stop or change paths when repeated actions no longer expose new UI.

This is deliberately lighter than a vision-only autonomous agent: the game
already exposes reliable keyboard actions, so screenshots are reserved for
observation and visual QA. The approach follows recent work on verifiable game
state and hybrid GUI agents:

- [GameWorld: Towards Standardized and Verifiable Evaluation of Multimodal Game Agents](https://huggingface.co/papers/2604.07429)
- [GUIrilla: A Scalable Framework for Automated Desktop UI Exploration](https://huggingface.co/papers/2510.16051)
- [ShowUI: One Vision-Language-Action Model for GUI Visual Agent](https://huggingface.co/papers/2411.17465)
- [ScreenAgent: A Vision Language Model-driven Computer Control Agent](https://huggingface.co/papers/2402.07945)

## Documents

- `findings.md`: prioritized findings with evidence and reproduction steps
- `play-log.md`: explored paths and observed screens
- [Playtest tools](../tooling/playtest/README.md) and [headless observations](headless-playtest.md)
- `screenshots/`: visual evidence referenced by the findings
