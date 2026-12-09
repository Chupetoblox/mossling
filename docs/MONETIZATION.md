# Monetization

Items are declared in `src/shared/config/Store.luau`. An item with `id = 0` has not been
created yet and is never offered, so the game is safe to publish at any point.

| Item          | Type              | Price (R$) | What it gives                                  |
| ------------- | ----------------- | ---------- | ---------------------------------------------- |
| Second Chance | Developer product | 49         | Get back up once per run, keeping size and form |
| 2x DNA        | Game pass         | 199        | Runs and the terrarium pay double              |
| Big Terrarium | Game pass         | 149        | 4 extra terrarium homes                        |
| Secret Form   | Game pass         | 199        | T-Rex look. Cosmetic only, same stats          |

## Rules

- No paid random items and no paid power in runs: the T-Rex changes only the look.
- Purchase prompts open only from a player action.
- Developer products are granted in `ProcessReceipt`, and only after the receipt is saved.
- Pass ownership is asked to Roblox and never saved, so free trials expire correctly.

## Surfaces

- Shop button and golden stand in the hub.
- Revive offer when knocked out, with a real 10 second window and a "No thanks" button.
- One contextual suggestion on the result screen.
- Black silhouette of the secret form in the hub, revealed once owned. Owners can wear it
  or take it off at the pedestal.

## Creating the items

Create the product and the passes in Creator Hub under the experience, then copy each id
into `Store.luau`. Name the fourth pass "Secret Form" so the purchase window keeps the
surprise, and describe it as a cosmetic look.
