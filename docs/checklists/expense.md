# Expense Tracker

## Main actions

- [ ] New account, Expense Tracker, "Test". In the walkthrough: Cash In 1,000, note "Salary". Balance 1,000.
- [ ] Cash Out 100, note "Milk", Save & exit. Total Cash In 1,000, Total Cash Out 100, Balance 900.
- [ ] Open "Milk", Edit: 120, "Milk and bread". Balance 880. Its History shows 100 before and 120 after.
- [ ] In the amount, open the calculator: 1200 + 350 x 2 - 50 / 5 gives 1,890. Leave without saving.
- [ ] Make a second Expense Tracker, "Test two". In Test: More, Transfer money, 500 to Test two. Test 380, Test two 500.
- [ ] Open the transfer in Test two and change it to 650. Test 230, Test two 650.
- [ ] Delete it in Test. Test 880, Test two 0. Both sides are gone. Undo on the bar: 230 and 650 again. Delete it once more.
- [ ] More, Recently deleted, lists the transfer with who deleted it. Put back, and delete it again.
- [ ] Daily, Weekly, Monthly, Yearly and the arrows: the totals follow the dates. Search "bread" finds one entry.
- [ ] Save & continue: two entries one after the other without leaving the form, then delete them.
- [ ] Typing a note offers notes used before, and the list does not lie under the keyboard.

## Faster entry

- [ ] All of this in Test two, so the amounts of Test stay. Cash In 1,000 "Salary" twice: the second asks first, Save anyway. Open Cash Out, tap Notes and pick "Salary": the form changes to Cash In and says so. Change back returns to Cash Out.
- [ ] Cash Out 500 "Petrol" on three different days. On a new Cash Out "Petrol 500" is in the row above the amount; a tap fills the form and saves nothing.
- [ ] Leave the amount empty and pick "Petrol": "500, as usual" is there to tap.
- [ ] Save Cash Out 500 "Petrol" twice today: the second asks first. Do not save leaves the form as it is.
- [ ] Type 5000 for "Petrol": it asks first. 2000 does not.
- [ ] Type 12,5 and 1,500 in the amount: "= 12.5" and "= 1,500" under it. With an Urdu or Arabic keyboard type 1250 in its own digits: 1250 shows.
- [ ] Open an entry, Repeat: a new form with its amount and note and the time of now. The old entry stays as it was.
- [ ] More, Cash Out, then Amount range 500 to 2,000: the list and the totals hold only those, and a line under the period says so. Its crosses bring every entry back.

## Quick line

- [ ] In Test two, the keyboard button beside Cash Out: type "5 hazar kiraya". It reads Cash Out, 5,000, kiraya. Enter saves it and the line stays open.
- [ ] "in 2000 salary" reads Cash In, 2,000, Salary, with the capital S of before. A tap on Cash In turns it to Cash Out, and back.
- [ ] "2 litres milk 340": 340 is offered under it. A tap makes it the amount, and the note is "2 litres milk".
- [ ] "petrol" alone says "Type an amount, like 500 petrol" and saves nothing.
- [ ] Undo beside the saved message: the entry is in Recently deleted.
- [ ] Speak "500 petrol" with the microphone of the keyboard, in English and in Urdu, and write down what it typed.

## Categories

Run `0031_cash_categories.sql` in Supabase first.

- [ ] In Test two, Cash Out 120 "Milk": the row under the note says "Category (optional)". Save it without touching the row, as before.
- [ ] Cash Out 120 "Milk" again, tap the row, Food, Save & exit. Open the entry: it has a line Category, Food. Its History has nothing new.
- [ ] A new Cash Out with the note "milk" shows "Food, as last time". The cross takes it off, and the entry is saved with none.
- [ ] Tap the row, New category, "food": "There is already a Food". "Petrol" with the pump is saved and is on the form.
- [ ] Edit the list: give Transport another name and picture. Remove Clothes. An entry that had it stays, with none.
- [ ] Reports, Insights: "Where the money went" has one line for Food, with its picture. The PDF and the CSV of Test two have a Category column, those of a book without categories do not.
- [ ] Share Test two with B as Can edit. The category is on B's screen too. B changes it, and A sees the change. As View only, B sees it and cannot change it.
- [ ] On B with the app from before this update: every entry, total and balance of Test two is the same.

## Monthly limit and Insights

- [ ] In Test two, before a limit: the home screen has no new line. Insights, Set a monthly limit, 20,000. The card says what is left, and so does a line under the period on the home screen. A tap on it opens Insights.
- [ ] Transfer 500 from Test two to Test: the line does not change. Cash Out 500: 500 less is left.
- [ ] Change the limit to less than was spent: "over the limit" in red, with all ten blocks filled. No notification comes.
- [ ] The eye in the bar hides both amounts of the line. All accounts on Insights shows no limit.
- [ ] Share Test two with B as Can edit: B sees the limit, changes it, and A sees the change. As View only, B sees it without Change.
- [ ] Read "This month in short" in a book of your own: is every sentence true, and would a person with little schooling understand each? Write down the ones they would not.
- [ ] A book with rent in each of the last three months lists it under "Comes back every month", with its amount and day. The button opens your Bills, To-do and Subscriptions account, or Add account. No entry and no reminder is made.

## Paper

- [ ] Reports, PDF and CSV: preview, then PDF sent. Its totals are those on the screen.
- [ ] Print opens the phone's print screen with the same paper.
- [ ] Export CSV opens in a spreadsheet app.

## No connection, and shared

- [ ] No connection: Cash Out 50, "Bus". It is there after a restart, and arrives on B.
- [ ] Share Test with B as Can edit with Show QR code to scan. On B: Sharing, Scan QR code. B sees 830.
- [ ] B adds Cash Out 30. A shows 800, who added it, and a notification.
- [ ] On B open Cash Out and type 250. On A change B to View only, and wait a minute. Save on B says "You can only view this account now. Nothing was saved." The 250 stays in the form, and no entry is added.
- [ ] A makes B Can edit again. On B open Cash Out and type 250. On A remove B from Test, and wait a minute. Save on B says "This account is no longer here. Nothing was saved.", and B's own accounts have no new entry. Then share Test with B again, as View only.
- [ ] As View only, B has no Cash In and no Cash Out, and an entry opens without Edit and Delete.
- [ ] B cannot choose Test in Transfer money, and has no Recently deleted in it.

## Only a phone shows

- [ ] Attach a photo: take one with the camera, save, open the entry and see it in full.
- [ ] Refuse the camera the first time it asks: the app says what to do and does not close.
- [ ] A long list scrolls smoothly, and the ad covers neither the last entry nor the buttons.

## Known

- [ ] Known: a photo stays on the phone that took it. It does not show on B.
