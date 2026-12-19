# Phase 7: Committee (group savings)

Goal: the person running a committee (BC) always knows who has paid this round, who is late,
and whose turn it is to take the pot.

Reuses people, reminders and Send a reminder from Phase 4 (see `CHANGELOG.md`).

### 7.1 Setting one up

- One committee per account: the amount each share pays per round, how often a round is
  (weekly, monthly, or every N days), and the start date.
- Members: name and optional phone, typed or picked from contacts. A member can hold more than
  one share, and pays and takes once for each.
- How the order of taking the pot is decided, chosen when setting up:
  - **By hand**: drag the shares into order.
  - **Draw it all now**: the wheel (7.2) is spun once for each round, one after another, until
    the whole order is set.
  - **Draw each round**: the order is left open, and the wheel is spun at each round to pick
    who takes that round's pot from the shares that have not taken it yet.
- The order of rounds that have not happened yet can still be changed; two members can swap.
- The number of rounds equals the number of shares.

### 7.2 The draw wheel

- A wheel with one slice for each share that has not taken the pot yet, each slice showing the
  member's name in its own colour. A member with two shares has two slices.
- Press **Start**: the wheel spins for a few seconds, slows down, and stops with the pointer on
  one slice. That member's name is shown large as the winner of the round, with a short
  celebration.
- The pick is truly random and every remaining share has the same chance. It is decided and
  saved at the moment Start is pressed, and the wheel is then animated to land on it, so
  closing the app mid-spin cannot be used to spin again.
- A result stays. Drawing a round again needs a confirmation, and the history shows that it
  was redrawn and by whom.
- When one share is left, it takes the last round with no spin.
- Only the owner and editors can spin. Members the account is shared with see the result, and
  see the spin itself if they are looking at the screen when it happens.
- The wheel fills the screen on a phone and sits in a large dialog on desktop, so it can be
  shown to the members in the room. With "reduce motion" on, the result shows without the spin.
- **Send the result** through WhatsApp or text message: who won this round.

### 7.3 Each round

- The list of members with Paid or Not paid. **Collect** marks a member paid and records the
  date; a part payment is allowed and shows what is still missing.
- Who takes the pot this round (with **Draw each round**, a **Spin the wheel** button until it
  is drawn), and **Pay out** to record that it was handed over, with the date.
- A round is complete when everyone has paid and the pot is paid out.

### 7.4 The main screen

- The current round: collected so far out of the full pot, who has not paid, whose turn it is,
  and the collection date.
- A timeline of every round: past (who took it), current, and to come.
- Per member: total paid, whether they have taken their pot, and rounds left.
- The committee is finished when every share has taken the pot once; it stays readable.
- Phone: the current round first, the timeline under it. Desktop and web: members on the left,
  the round grid (members down, rounds across, paid or not in each cell) beside it.

### 7.5 Reminders

- To me: before the collection day, on the day, and afterwards while anyone has not paid.
- **Send a reminder** to a member who has not paid, through WhatsApp or text message, with the
  message already written; and one to tell the member whose turn it is.

### 7.6 Sharing

- Shared with members as view only, everyone sees who has paid and the order.

### Key tables

All new: `committees` (amount, frequency, start), `committee_shares` (person, position in the
order, empty until drawn), `committee_draws` (round, the share picked, when, by whom, redrawn
or not), `committee_payments` (share, round, amount, date), `committee_payouts` (round, share,
date). People come from the `people` table of Phase 4.

### Acceptance criteria

- [x] 10 shares of 5,000 monthly: a pot of 50,000, 10 rounds, a collection date for each.
- [x] A member with two shares owes 10,000 a round and appears twice in the order.
- [x] A part payment shows the member as part paid with the amount missing.
- [x] Changing the order moves only rounds that have not been paid out.
- [x] The wheel shows only shares that have not taken the pot, spins for a few seconds and
      stops on the share that was picked; that share is set for the round.
- [x] Over many draws every remaining share is picked about equally often (one test).
- [x] Closing the app during a spin and reopening shows the same winner, not a new spin.
- [x] A redraw asks for confirmation and is recorded.
- [x] After the last payout the committee shows as finished.
- [x] An unpaid member after the collection day shows as late, and I am reminded.
- [x] Tests cover the schedule, shares, part payments and the finished state.
- [x] Existing accounts and the Expense Tracker are unchanged (rule 1).
