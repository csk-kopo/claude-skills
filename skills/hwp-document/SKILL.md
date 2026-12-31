---
name: hwp-document
description: Create Hangul (한글, .hwpx) documents on this Windows PC by driving the installed Hancom Office 2024. Use whenever the user wants a 한글 문서, 한글 파일, hwp or hwpx, including 보고서, 회의록, 공문, 계획서, 안내문 or a table "in 한글", or asks to turn notes, Excel/CSV data or text into a 한글 document, even if they do not mention the file extension. Not for Word (.docx), PDF or Google Docs, nor when 한글 only means the Korean language.
---

# 한글 문서 만들기

`scripts/make_hwpx.ps1` opens a separate, automated Hangul, writes the content described in a JSON file, saves a new `.hwpx`, and reads the saved file back.

## Steps

1. Settle the content first. Ask only when something essential is missing; never invent names, dates or figures to fill a form.
2. Write the content to a UTF-8 JSON file in a temporary folder:

   ```json
   {
     "blocks": [
       { "type": "title", "text": "회의록" },
       { "type": "para", "text": "일시: 2027년 1월 5일" },
       { "type": "heading", "text": "1. 논의 내용" },
       { "type": "bullets", "items": ["첫째 안건", "둘째 안건"] },
       { "type": "table", "header": true, "rows": [["할 일", "담당"], ["자료 정리", "미정"]] },
       { "type": "pagebreak" }
     ]
   }
   ```

   Those six block types are all there is. `header: true` makes the first row bold.
3. Tell the user, **before** running, that Hangul may show a security window asking to allow access to the new file, and that they should check the file name and press "접근 허용". The script waits until they answer.
4. Run it in the background, since it can wait on that window for a long time:

   ```powershell
   powershell -NoProfile -ExecutionPolicy Bypass -File "$env:USERPROFILE\.claude\skills\hwp-document\scripts\make_hwpx.ps1" -Spec "C:\path\content.json" -Out "C:\path\회의록.hwpx"
   ```

5. The run succeeded only if it prints `OK`. Compare the table count and text it prints with what was asked, then give the user the file.

## Limits and safety

- Leave Hangul's windows for the user to answer: the file-access prompt, 사용성 데이터 수집 동의, sign-in. They are the user's security and privacy choices. Do not click them, and do not register a module or change the registry to suppress them.
- The script will not overwrite a file. Pick a new name, because the existing one may be the user's own work.
- The user may have Hangul open with unsaved work. If a run hangs, stop only the script and the `Hwp.exe` it started: its command line contains `-Automation` and it appeared after the run began. Never stop every `Hwp.exe`.
- If it hangs without saving, a Hangul window is most likely waiting. Ask the user to look for it, including behind other windows and on the taskbar.
- Editing existing documents, and precise layouts such as 결재란, margins and fonts, are not covered or tested. Say so, and work only on a copy if the user wants to try.
- Hancom's own MCP servers under `C:\Program Files (x86)\HncTools` refuse callers other than Hancom's programs. Do not try to get around that.
