/// After changing it, run `dart run tool/make_privacy_html.dart`: a test fails if web/privacy/index.html differs.
/// The text `usageNote` says the same in short, in the Welcome and in Help: change both together.
library;

class PolicySection {
  final String title;
  final String? intro;
  final List<String> bullets;
  final String? outro;

  const PolicySection(
    this.title, {
    this.intro,
    this.bullets = const [],
    this.outro,
  });
}

const privacyUpdated = '1 January 2027';
const privacyEmails = ['abbaskhan357@gmail.com', 'azaz.hussain619@gmail.com'];
const privacyUrl = 'https://abbas357.github.io/cashflow/privacy/';
const deleteAccountUrl = 'https://abbas357.github.io/cashflow/delete-account/';

const privacyIntro =
    'Cash Flow is a cash book for Android and the web, made by Abbas Khan & Syed Azaz Hussain Shah. This policy explains '
    'what the app collects, why, who can see it, how long it is kept and how you can delete it.';

const privacySections = <PolicySection>[
  PolicySection(
    'The short version',
    bullets: [
      "Until you sign in, your accounts and entries stay on your device. If backup is on in your phone's settings, Android keeps a copy of them in your own Google account. The developer cannot see it.",
      'To count users and find faults, the app sends a random ID, your country, currency and device type, a few counts of how the app is used, and a crash report when something breaks. Never your name, amounts or entries. You can turn this off or delete it in Settings.',
      'If you sign in with Google, your accounts and entries are also stored in the cloud, so they stay safe and reach your other devices and the people you share with.',
      'The Android app shows one small ad banner, from Google AdMob. Ads never see your accounts or entries, and your data is not sold.',
    ],
  ),
  PolicySection(
    'What stays on your device',
    intro: 'These are kept in the app on your device:',
    bullets: [
      'Your accounts, entries, notes and change history, and the categories and monthly limit of a cash book, if you set them, until you sign in.',
      'People you record in a Debt Tracker, with the phone number and email you enter for them, until you sign in.',
      "A Shop's products, stock, sales and till counts, and the customers and suppliers you record in it with the phone number you enter for them, until you sign in.",
      "A Committee's members, with the phone number and email you enter for them, and their payments, draws and payouts, until you sign in.",
      "The people in a Group Expenses account, with the phone number and email you enter for them, and the expenses, splits and payments between them, until you sign in.",
      'The units in a Rent and Tenants account with their address, the tenants with the phone number you enter for them, the rent, advance and dates of each tenancy, the rent collected and the costs, until you sign in.',
      "A Fee Collection account's groups with their fees, the members with the phone number you enter for them (theirs or a parent's), the day each joined or left, their fees, one-time charges and the fees collected, until you sign in.",
      "A Staff and Salary account's employees with the phone number and role you enter for them, their salary or daily wage and any raise, the day each joined or left, their advances, bonuses, deductions, days absent or worked and the salaries paid, until you sign in.",
      "An Invoices account's business details, its customers with the phone number and email you enter for them, the saved items, every estimate and invoice with its lines, discount, tax, dates and note, and each payment received, until you sign in.",
      "A Grocery and Ration account's household items with their units, usual quantities and the prices you type, each month's list and budget, and each purchase with its quantity, price, day and the shop you name, until you sign in.",
      "A Bookings and Rentals account's things you hire out with their rates, how many you have and the deposit, its customers with the phone number you enter for them, every booking with its dates, place, things, charges, discount and note, and each payment, deposit and refund, until you sign in.",
      "A Clinic account's name, address and phone, its doctors with their share, its services with their fees, its patients' names, the phone number and age you enter for them, every visit with its date, doctor, token, services, fees, discount and reason, next visit date and whether the patient was seen, each payment, cost and payment to a doctor, until you sign in. It keeps no diagnosis, prescription or test result.",
      "A Bus Fare account's company name, address and phone, its buses with their seats and a small photo if you add one, its routes, fares and timetable, every trip with its driver, conductor and costs, and its passengers: their name, the mobile number, email and identity card number you enter for them, their seats with from, to and fare, man or woman if you mark it, whether they boarded, and each payment and refund, until you sign in.",
      "A Tailor account's shop name, address and phone, its garments, prices and lists of measurements, and its customers: their name, the mobile number, email, identity card number and note you enter for them, whether they are a man, a woman or a child, their body measurements with the date and style of each set, their orders with the garments, cloth, trial and delivery days, and each payment, until you sign in.",
      "A Bills, To-do and Subscriptions account's bills, each with its name, amount, due day, note and every payment, and its things to buy, collect or pay, each with its title, amount, day, time, steps, note and whether it repeats, the person it is with and the phone number you enter for them, each part paid or collected, and when it was finished or dropped, until you sign in.",
      "An Instalment Plans account's name, address, phone and your own identity card number for its papers, and its plans: the name of the person who pays you or whom you pay and of up to two guarantors, with the mobile number, email, identity card number and address you enter for them, what the plan is for with its serial number, the prices, the advance, every due day and amount, every change to them with its reason, and each payment, discount and late charge, until you sign in.",
      'Receipt photos you attach, bill photos on a group expense, photos of a customer\'s cloth in a Tailor account, and product photos you add to a Shop. They are not uploaded, even when you are signed in. The photo of a bus is the one exception: a small copy of it is kept in the account, so that it prints on the tickets of every device.',
      'Your address and phone number, which are printed on the reports, rent receipts, fee receipts, salary slips, booking slips, visit receipts, bus tickets, tailor receipts, instalment papers and payment receipts you create, and a Shop\'s address and phone, printed on its receipts.',
      'Your name, which is also printed on reports. If you sign in, it is stored with the changes you make, as described below.',
      'Your settings, such as currency and theme.',
      'Backups the app makes by itself: copies of your accounts, entries and the people in them, without the photos, kept in the app\'s own storage. The newest seven stay, and up to three made before an update of the app and three before a restore. All of them are removed when you delete all data, sign out, delete your account or remove the app.',
    ],
    outro:
        'A backup you send or export, and PDF and CSV files, are saved or shared only where you choose.',
  ),
  PolicySection(
    'Usage statistics',
    intro:
        'To count how many people use Cash Flow in each country, the app sends the following to our cloud '
        'provider, Supabase, whether or not you have signed in:',
    bullets: [
      'A random ID created for this installation. It is not linked to your Google account.',
      'Your country, worked out on your device from your SIM, mobile network, time zone or language setting. The app does not use GPS and asks for no permission to do this.',
      'Your currency.',
      'Your device type, for example Android or web.',
    ],
    outro:
        'Your name, address, email, phone number, accounts and entries are never part of this. As with any '
        'internet connection, Supabase can see your IP address when the app connects; it is not stored with '
        'these statistics. You can see this information and delete it in Settings, under Usage statistics, '
        'which also stops the app sending it from that device, and turns off the two below.',
  ),
  PolicySection(
    'Usage counts and crash reports',
    intro:
        'To see how the app is used and to find faults, the app also sends the following to Supabase, whether or '
        'not you have signed in. Neither holds a name, an amount, an entry, a note or anything you typed. One '
        'switch in Settings, under Usage statistics, turns both off. If you used the app before 29 December 2026, '
        'neither is sent until the app has told you about them.',
    bullets: [
      'Counts, one set for this installation, kept with its random ID: the version of the app, your language, whether you are signed in, whether something was written the first time the app was used, which account types were opened, which walkthroughs were finished or skipped, whether a backup file was saved, and whether an entry was started from a shortcut on the app\'s icon. Settings shows them as they are sent.',
      'A crash report, when something in the app breaks: the kind of error, the place in the code where it happened, the version of the app and the device type, and on Android the model of the phone and its Android version. It does not hold the text of the error, and no ID of any kind, not even the random one.',
    ],
  ),
  PolicySection(
    'If you sign in with Google',
    intro: 'Signing in is optional. If you do, the following is stored in the cloud so your books stay in step on every device:',
    bullets: [
      'From Google: your name, email address, profile photo and account ID. Cash Flow never sees your Google password.',
      "Your accounts, each account's currency if you set one, the categories and monthly limit of a cash book, if you set them, entries, amounts, dates, notes and change history, including the name shown with each change.",
      'People you record in a Debt Tracker (their name, and the phone number and email if you enter them), and the money given, taken and returned with them.',
      "A Shop's products, stock, sales, receipts and till counts, and its customers and suppliers (their name, and the phone number if you enter it) with what they owe or are owed.",
      "A Committee's members (their name, and the phone number and email if you enter them), what each paid in every round, the draws of who takes the pot and the payouts.",
      'The people in a Group Expenses account (their name, and the phone number and email if you enter them), each expense with who paid it and how it was split, and the payments between them. Which person in the group is you is stored with your account ID.',
      "A Rent and Tenants account's units and their address, its tenants (their name, and the phone number if you enter it), each tenancy's rent, due day, advance and dates, the rent collected and each unit's costs.",
      "A Fee Collection account's groups and their fees, its members (their name, and the phone number if you enter it), the day each joined or left, their own fees and any change to them, one-time charges and the fees collected.",
      "A Staff and Salary account's pay day, its employees (their name, and the phone number and role if you enter them), each one's salary or daily wage and raises, the day each joined or left, every advance, bonus, deduction and day absent or worked with its reason, and the salaries paid.",
      "An Invoices account's business details (name, address, phone, tax number and footer), its customers (their name, and the phone number and email if you enter them), the saved items with their prices, every estimate and invoice with its number, lines, discount, tax, dates and note, and each payment received with how it was paid.",
      "A Grocery and Ration account's household items (name, unit, usual quantity, category and price), each month's list and budget, and each purchase with its quantity, price, day and the shop if you name one. It keeps no other people.",
      "A Bookings and Rentals account's things hired out (name, how each is charged, rate, how many and deposit), its customers (their name, and the phone number if you enter it), every booking with its dates and times, place, things, extra charges, late or damage charges, discount and note, when it went out, came back or was cancelled, and each payment, deposit and refund with how it was paid.",
      "A Clinic account's details (name, address and phone), its doctors (name and share), its services (name, fee and whether the share applies), its patients (their name, and the phone number and age if you enter them), every visit with its date and time, doctor, services and fees, discount or free visit and its reason, next visit date and when the patient was seen, each payment with how it was paid, its costs and each payment to a doctor. It holds no diagnosis, prescription, test result or other health information.",
      "A Bus Fare account's company details (name, address, phone and the line at the foot of a ticket), its buses (name, number plate, class, what is on board, their seats, and a small copy of a photo if you add one), its routes with their stops and fares, the timetable, every trip with its day, time, driver and conductor (name, and phone if you enter it) and its costs, and its passengers (their name, and the mobile number, email and identity card number if you enter them), each seat with its from, to and fare, man or woman if you mark it, whether the passenger boarded, reservations and cancellations, and each payment and refund with how it was paid.",
      "A Tailor account's shop details (name, address, phone, the line at the foot of a receipt and the usual unit), its garments with their prices, measurements and styles, its customers (their name, customer number, whether they are a man, a woman or a child, and the mobile number, email, identity card number and note if you enter them), every set of their body measurements with its date, style and note, every order with its garments, prices, cloth, trial and delivery days, discount and how far each garment is, and each payment with how it was paid. A photo of a customer's cloth stays on your device.",
      "A Bills, To-do and Subscriptions account's bills (name, category, amount, how often each comes, its due day, note and when you are reminded) with every payment and time skipped, and its things to buy, collect or pay (title, kind, amount, day, time, note, whether it is important, whether it repeats and when you are reminded), their steps, the person each is with (their name, and the phone number if you enter it), each part paid or collected with its day, and when each was finished or dropped. Who finished it is stored with their account ID.",
      "An Instalment Plans account's details for its papers (name, address, phone, your own identity card number if you enter it, and the line at the foot of a paper), its plans (what each is for, its serial number, cash price, instalment price, advance, due days and amounts, note, and each change to them with its reason), the people in them and their guarantors (their name, and the mobile number, email, identity card number and address if you enter them), and each payment, discount, late charge and amount given back with how it was paid.",
    ],
  ),
  PolicySection(
    'Sharing an account',
    intro: 'Sharing happens only when you choose it:',
    bullets: [
      'People you share an account with can see its entries and history, and the name shown with each change.',
      'When you invite someone by email, their address is stored so the invitation can reach them. An invitation can also be a QR code that you show them.',
      'Your name and email can be shown to the other members of a shared account.',
    ],
  ),
  PolicySection(
    'Your payment details',
    intro:
        'The payment details you enter for an account (a text such as a bank account or wallet number, and the text of '
        'your own payment code) are stored on your device and, once you sign in, in the cloud with that account. '
        'Everyone the account is shared with can see them. They are printed on the papers and put into the messages you '
        'choose to send. Cash Flow does not check them, does not pass them to any bank or payment service, and never '
        'moves money.',
  ),
  PolicySection(
    'Other people you record',
    intro:
        'A Debt Tracker keeps the people you lend money to or borrow it from, a Shop the customers and '
        'suppliers you record, a Committee its members, a Group Expenses account the people who share '
        'the costs, a Rent and Tenants account your tenants, a Fee Collection account your members or '
        'students, a Staff and Salary account your employees, an Invoices '
        'account your customers, a Bus Fare account your passengers, a Tailor account your customers with their '
        'measurements, a Bills, To-do and Subscriptions account the people you will collect from or pay, and an Instalment Plans account '
        'the people you sell to or buy from, with their guarantors. Only add people who would expect you to keep such a record.',
    bullets: [
      'You choose what to enter: a name, and if you wish a phone number and an email address. A passenger of a Bus Fare account, a customer of a Tailor account and the people and guarantors of an Instalment Plans account can also have an identity card number, and those of an Instalment Plans account an address.',
      'An identity card number is always optional. For a passenger it is kept on the one ticket it was typed for and is not added to the person for a later one. A ticket shows only its last four characters. The passenger list of a trip, made for the driver and for a check on the road, shows it in full. It is in no other paper, in no message and in no QR code. For a customer of a Tailor account it is kept with the customer and shown only on their page in the app: it is on no receipt, work slip, measurement card or message. In an Instalment Plans account it is kept with the plan, for the buyer or seller and for each guarantor, and is printed in full on one paper only: the agreement you both sign. It is on no receipt, statement or message.',
      'The body measurements of a Tailor account are used only to make the clothes. They are on the work slip and on the measurement card, and never on a receipt. Write down a child\'s only when their parent has asked for the clothes.',
      "Picking someone from your contacts uses your phone's own contact picker. It hands Cash Flow only the one person you tap, so the app cannot read the rest of your contacts and asks for no permission to.",
      'These details are kept like your entries: on your device, in the cloud once you sign in, and visible to the people you share that account with.',
      'Send a reminder writes a message for you to send from your own WhatsApp, text messages or email app, or to copy. Cash Flow itself sends no email and no text message to anyone.',
      'If you are signed in and the email you entered belongs to a Cash Flow user, that person gets a push notification when the debt is recorded, the day before it is due, on the day, and a few times while it is overdue. It shows your name, the amount and the due date. Each is sent once and only a few are sent a day. They go out when your app syncs, so one can come late or not at all on a day you do not open Cash Flow. Turn this off in Settings, under Tell the other person. The debt never appears in their app.',
      'If someone recorded a debt with your email and you would rather not be told, ask them to remove your email or contact us.',
      "A Shop's customers and suppliers are never notified by Cash Flow. A receipt or reminder you send them goes from your own WhatsApp, text messages or email app.",
      'The people in a group are never notified by Cash Flow either. A summary or reminder you send them goes from your own WhatsApp, text messages or email app.',
      'Tenants are never notified by Cash Flow either. A rent receipt or reminder you send them goes from your own WhatsApp, text messages or email app.',
      'Members of a Fee Collection account, and their parents, are never notified by Cash Flow either. A fee receipt or reminder you send them goes from your own WhatsApp, text messages or email app, one at a time, even when you remind everyone who has not paid.',
      'Employees are never notified by Cash Flow either. A salary slip you send them goes from your own WhatsApp, text messages or email app. Their pay is kept only for your own record; Cash Flow does no payroll, tax or bank transfer.',
      'The customers of an Invoices account are never notified by Cash Flow either. An invoice, receipt, statement or reminder you send them goes from your own WhatsApp, text messages or email app.',
      'Passengers of a Bus Fare account are never notified by Cash Flow either. A ticket or reminder goes from your own WhatsApp, text messages, email or another app you choose. The QR code on a ticket holds the ticket number and nothing about the passenger.',
      'The customers of a Tailor account are never notified by Cash Flow either. A receipt, measurement card or reminder you send them goes from your own WhatsApp, text messages, email or another app you choose.',
      'The people named in a Bills, To-do and Subscriptions account are never notified by Cash Flow either. A reminder you send them goes from your own WhatsApp, text messages or email app.',
      'The people in an Instalment Plans account and their guarantors are never notified by Cash Flow either. An agreement, receipt, statement or reminder you send them goes from your own WhatsApp, text messages, email or another app you choose, one at a time, even when you remind everyone who is due.',
    ],
  ),
  PolicySection(
    'Notifications',
    bullets: [
      'On Android, after you sign in, your phone registers a notification token with Google\'s Firebase Cloud Messaging. It is stored with your account and removed when you sign out or turn these notifications off in Settings.',
      'When someone changes a shared account, the other members are notified with who made the change, the type of entry, the amount and the note. On Android this message passes through Firebase.',
      'On the web, your browser shows these notifications itself while the page is open.',
      'When someone finishes a thing to do in a shared Bills, To-do and Subscriptions account, the app on your own device shows who finished it, its title and the amount, after it syncs. No server sends this.',
      'Due date reminders are set on your phone, or shown by your browser while the page is open. They are not sent from a server. Turn them off in Settings.',
    ],
  ),
  PolicySection(
    'Ads on Android',
    intro:
        'The Android app shows a banner ad from Google AdMob at the bottom of the home screen. The web app has no ads. '
        'To choose and count ads, Google AdMob collects from your phone:',
    bullets: [
      "Your phone's advertising ID, which you can reset or delete in your phone's Google settings.",
      'Your IP address, rough location worked out from it, and device details such as model and language.',
      'Which ads were shown and tapped.',
    ],
    outro:
        'Your accounts, entries, notes, name, address and email are never given to AdMob. In Europe, the UK and '
        'places with similar laws, the app asks before personalised ads are shown, and you can change your answer '
        "in Settings, under Ad privacy choices. Google's use of this data is explained at "
        'https://policies.google.com/technologies/ads.',
  ),
  PolicySection(
    'Permissions on Android',
    bullets: [
      'Internet: for sign-in, sync, usage statistics, crash reports, how-to videos and ads.',
      'Advertising ID: added by Google AdMob, for the ads described above.',
      'Notifications: to tell you about changes in shared accounts and to remind you of money due.',
      'Run at startup: so reminders set for later are set again after the phone restarts.',
      'Camera: only when you choose to scan an invitation QR code, a barcode or a bus ticket, or take a photo of a receipt, a bill, a product, a bus or a customer\'s cloth. Scanning reads the code on your device; no picture is kept or sent.',
    ],
    outro:
        'Photos you attach and people you pick from your contacts are chosen by you with the phone\'s own '
        'pickers. Cash Flow does not read your contacts, messages or precise location.',
  ),
  PolicySection(
    'Who provides these services',
    bullets: [
      'Supabase stores the cloud data and runs sign-in. Its servers for Cash Flow are in Mumbai, India, so your data may be handled outside your country.',
      'Google provides Google sign-in, and Firebase Cloud Messaging and AdMob ads on Android.',
      'GitHub Pages hosts the web app and, like any web host, can see your IP address when you open it.',
      'YouTube, from Google, plays the how-to videos. Nothing is sent to it until you press one. Then it can see your IP address, details of your device and which video you watch, as on any page with a YouTube video, but nothing of your accounts or entries. Google explains its use at https://policies.google.com/privacy.',
    ],
    outro:
        'Your accounts and entries are not sold or used for advertising, and they are not given to anyone else '
        'unless the law requires it.',
  ),
  PolicySection(
    'How your data is protected',
    intro:
        'Data travels over encrypted HTTPS connections. In the cloud, access rules let only you and the people '
        'you share an account with read it. Data on your device relies on your device\'s own security, such as '
        'its screen lock. The app lock you can turn on in Settings keeps the app closed to someone who picks up '
        'your device. It does not encrypt your books. Its PIN is not stored, only a value worked out from it, '
        'on this device, and a fingerprint or face stays with the phone: the app learns only yes or no. '
        'No system is completely secure, so keep your device and Google account protected.',
  ),
  PolicySection(
    'How long data is kept, and deleting it',
    bullets: [
      'On your device: until you use Settings, Delete all data, or remove the app. Signing out removes the copy on that device.',
      'In the cloud: until you delete your account, so your books are there when you sign in again. An entry or person you delete is kept marked as deleted so the deletion can reach your other devices, and it is removed for good when your account is deleted. A note of which notifications were sent about a debt, so none is sent twice, goes with that debt\'s account.',
      'Deleting your account: use Settings, Delete account in the app, or visit $deleteAccountUrl. It happens at once and cannot be undone. Entries you added to accounts other people own stay in their books, shown as made by "Deleted user". Technical logs at Supabase may mention your account until they expire shortly afterwards.',
      'Project accounts are no longer part of Cash Flow. What was written in one before is kept in the same places, unused, until your account or the data on your device is deleted.',
      'Usage statistics and usage counts: kept until you delete them in Settings, with Delete this information, and removed when you delete your account. Removing the app does not remove them, so delete them in Settings first if you want them gone.',
      'Crash reports: deleted after 90 days. A crash report has no ID, so it cannot be found for one person or deleted on its own before that.',
    ],
  ),
  PolicySection(
    'Your choices',
    intro:
        'You can use Cash Flow without signing in, and sign out at any time. You can correct your details in the '
        'app, and email us to ask what we hold about you or to have it corrected or deleted.',
  ),
  PolicySection(
    'Children',
    intro:
        'Cash Flow is not directed at children under 13, and we do not knowingly collect their information. If '
        'you believe a child has used it, email us and we will delete what we hold.',
  ),
  PolicySection(
    'Changes to this policy',
    intro:
        'If this policy changes, the new version will appear in the app and at $privacyUrl with a new date at the top.',
  ),
  PolicySection(
    'Contact',
    intro: 'For questions or requests about your privacy, contact Abbas Khan or Syed Azaz Hussain Shah at abbaskhan357@gmail.com or azaz.hussain619@gmail.com.',
  ),
];
