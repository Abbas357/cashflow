"""Makes the copy of the app that is drawn, with what only the pictures need. The app itself is not touched."""
import re
import shutil
import subprocess
import sys
from pathlib import Path

REPO = Path(__file__).resolve().parents[2]
to = Path(sys.argv[1]) / 'app'

for part in ('lib', 'test', 'tool', 'assets'):
    shutil.rmtree(to / part, ignore_errors=True)
    shutil.copytree(REPO / part, to / part)
for part in ('pubspec.yaml', 'pubspec.lock', 'analysis_options.yaml'):
    shutil.copy(REPO / part, to / part)
if not (to / '.dart_tool').exists():
    subprocess.run(['flutter', 'pub', 'get'], cwd=to, check=True, stdout=subprocess.DEVNULL)


def change(path, *pairs):
    s = path.read_text()
    for old, new in pairs:
        s = re.sub(old, new, s)
    path.write_text(s)


# In a test, text whose style names no font is drawn as blocks.
change(to / 'lib/core/theme/app_theme.dart', (r'TextStyle\(', "TextStyle(fontFamily: 'Roboto', "))
for f in ('reports/drawn_sheet.dart', 'bus/bus_papers.dart', 'tailor/tailor_papers.dart', 'instalments/plan_papers.dart', 'instalments/plan_receipt.dart'):
    change(to / 'lib/ui' / f, (r'(?<!Default)TextStyle\(', "TextStyle(fontFamily: 'Roboto', "))
for f in (to / 'lib/ui').rglob('*.dart'):
    change(f, (r'(textStyle: *(?:const *)?(?:WidgetStatePropertyAll\((?:const *)?)?)TextStyle\(', r"\1TextStyle(fontFamily: 'Roboto', "))
# The field is let go while its dialog is still closing, which stops a debug build.
change(to / 'lib/ui/grocery/grocery_forms.dart', (r'(?m)^ +ctrl\.dispose\(\);$', ''))
# Six months of savings: the names of twelve do not fit under the chart on a phone.
change(to / 'test/screenshots_test.dart', (r'Duration\(days: daysAgo\)\)\.add\(const Duration\(hours: 10\)\)', 'Duration(days: daysAgo > 170 ? daysAgo ~/ 2 : daysAgo)).add(const Duration(hours: 10))'))
# The videos are public: no number that could be someone's, no real name or brand.
change(
    to / 'test/screenshots_test.dart',
    (r"'(?:0|\+92 ?)\d{2,3} ?\d{7}'", "'0300 0000000'"),
    (r"'\+92 \d{3} \d{7}'|phone: '03[^']*\$[^']*'", lambda m: m[0].split("'")[0] + "'0300 0000000'"),
    (r"'0\d{2} \d{4} \d{4}'", "'000 0000 0000'"),
    (r"'\d{5}-[^']*-\d'", "'00000-0000000-0'"),
    ('Abbas Khan', 'Adeel Shah'),
    ('Abbas Design', 'Bright Design'),
    ('Dr Abbas', 'Dr Adeel'),
    (r'Bank transfer to [^.]*\.', 'Please pay within 15 days.'),
    ('Khyber Coaches', 'Blue Sky Coaches'),
    ('Daewoo', 'Green Line'),
    ('Netflix', 'Films and series'),
    ('Imtiaz', 'City Mart'),
    ('Honda 125', 'Motorbike 125'),
    ('Samsung A15', 'Phone 128 GB'),
    ('iPhone 13', 'Laptop 14 inch'),
    ('Volvo 60', 'Coach 60'),
    ("'352099001761481'", "'350000000000000'"),
)
