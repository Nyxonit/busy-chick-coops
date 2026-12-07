# Adds photo support to the Telegram bot script. Safe to run twice.
import re, shutil, py_compile, sys
P = sys.argv[1] if len(sys.argv) > 1 else "/root/gwen_bot.py"
s = open(P).read()
if "filters.PHOTO" in s:
    print("Already done. Nothing to change."); sys.exit()
shutil.copy(P, P + ".bak")
n = 0
s, k = re.subn(r"filters\.TEXT\s*,\s*on_msg", "filters.TEXT | filters.PHOTO, on_msg", s, count=1); n += k
s, k = re.subn(r"text = update\.message\.text[ \t]*\n",
               'text = update.message.text or update.message.caption or "What is in this picture?"\n', s, count=1); n += k
s, k = re.subn(r'"content": text\}\)',
               '"content": text, "images": [bytes(await (await update.message.photo[-1].get_file()).download_as_bytearray())] if update.message.photo else None})', s, count=1); n += k
if n != 3:
    print("FAILED: only %d of 3 edits matched. File left unchanged." % n); sys.exit(1)
open(P, "w").write(s)
try:
    py_compile.compile(P, doraise=True)
except Exception as e:
    shutil.copy(P + ".bak", P); print("FAILED, backup restored:", e); sys.exit(1)
print("OK: photo support added. Now start the bot.")
