# Shiru expression-aware experience

## Character identity
- Use the approved canonical asset: `assets/images/Cheerful White Puppy with Teal S Tag.webp`.
- Preserve the same fluffy white coat, face proportions, floppy ears, teal collar and round S tag.
- Never substitute a different dog, emoji, hand-drawn approximation, or copyrighted character.
- Profile avatars are separate from Shiru and remain user-selected.

## Mood API and screen mapping
The shared `ShiruMood` enum keeps emotional intent explicit and independent of navigation:
- Welcome: `welcoming`
- Budget below 50%: `celebrating`
- Budget 50% to below 80%: `happy`
- Budget 80% to below 100%: `concerned`
- Budget at or above 100%: `worried`
- Ask Shiru: `helpful` / `thoughtful`
- Add Expense: `attentive`
- People & Splits: `friendly`
- Empty states: `sleepy` or `curious` when added to the relevant state.

Budget mood is derived from the live budget utilization already calculated by Home. No finance calculations or API behavior are changed by the mascot.

## Expression artwork status
The mood API and screen placements are in place. The current repository contains only the single approved master image, so every mood still renders that same canonical image; motion and accessibility descriptions vary by mood. Distinct facial expressions must not be faked with emojis, filters, or inconsistent artwork. Add one separately approved, transparent expression asset per mood in a follow-up asset commit, then map the mood to that asset in `ShiruMascot`.

Required expression set:
1. Welcoming / waving
2. Happy / proud (within budget)
3. Celebrating (savings)
4. Thoughtful / helpful (Ask Shiru)
5. Attentive (Add Expense)
6. Friendly (People & Splits)
7. Concerned (near budget limit)
8. Worried but encouraging (over budget)
9. Sleepy / curious (empty states)

## Validation
- Keep the mascot component shared; do not duplicate image rendering per screen.
- Run Flutter analyze, Flutter tests and Android debug APK build in CI.
- Verify the budget thresholds on device with under-limit, near-limit and over-limit data.
