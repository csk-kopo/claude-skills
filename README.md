# claude-skills

[Claude Code](https://claude.com/claude-code)에 새 능력을 더해 주는 스킬 모음입니다.
설치해 두면 평소처럼 말로 부탁하기만 해도 Claude가 알맞은 스킬을 골라 씁니다.

## 스킬 목록

| 스킬 | 하는 일 | 필요한 환경 |
| --- | --- | --- |
| [hwp-document](skills/hwp-document/SKILL.md) | 말로 설명한 내용을 한글 문서(`.hwpx`)로 만들기 | Windows, 한컴오피스 한글(2024에서 확인) |

## 설치

1. [ZIP 내려받기](https://github.com/csk-kopo/claude-skills/archive/refs/heads/main.zip) 후 압축을 풉니다.
2. 압축을 푼 폴더(`install.ps1`이 보이는 곳)의 주소창에 `powershell`을 입력하고 Enter를 누릅니다.
3. 아래 명령을 실행합니다.

   ```powershell
   powershell -ExecutionPolicy Bypass -File .\install.ps1
   ```

4. Claude Code를 새로 시작합니다.

스킬은 `내 사용자 폴더\.claude\skills`에 복사됩니다. 새 버전으로 바꿀 때는 명령 끝에 `-Force`를 붙이세요. 같은 이름의 기존 스킬을 덮어씁니다.

## 사용 예

> 오늘 회의 내용을 한글 문서로 만들어 줘. 할 일은 표로 정리해 줘.

제목, 소제목, 본문, 글머리표, 표, 쪽 나눔을 지원합니다. 저장할 때 한글이 파일 접근을 허용할지 물으면, 파일 이름을 확인하고 직접 **접근 허용**을 눌러 주세요. 기존 문서 수정과 결재란 같은 정밀한 서식은 아직 지원하지 않습니다.

입력 형식은 [examples/meeting-minutes.json](examples/meeting-minutes.json)에서 볼 수 있습니다.

## 여러 PC에서 이어서 작업하기

`-Link`로 설치하면 복사하지 않고 이 폴더를 연결합니다. 스킬을 고치면 바로 적용되고, 그대로 커밋할 수 있습니다.

```powershell
git clone https://github.com/csk-kopo/claude-skills.git
cd claude-skills
powershell -ExecutionPolicy Bypass -File .\install.ps1 -Link
```

다른 PC에서는 작업 전에 `git pull`, 작업 후에 `git push`를 하면 됩니다.

## 폴더 구조

```text
skills/<스킬 이름>/SKILL.md   스킬 설명과 사용 절차
skills/<스킬 이름>/scripts/   스킬이 실행하는 스크립트
examples/                     입력 예시
install.ps1                   설치 스크립트
```
