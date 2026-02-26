# DailyDigest 사용 가이드 📧→📝

> 코딩 지식 없이도 쉽게 사용할 수 있는 완전 자동화 이메일 요약 시스템

---

## ✨ 완성된 기능

✅ Gmail 계정 2개 연동 (Work + Personal)
✅ 디자인 관련 이메일 자동 필터링
✅ 이메일 링크 자동 방문 및 요약
✅ Apple Notes 자동 저장
✅ 중복 노트 자동 관리

---

## 🚀 가장 쉬운 사용 방법

### 방법 1: 인터랙티브 메뉴 (추천!)

터미널을 열고:

```bash
cd ~/Desktop/AI_projects/Daily_UX_summary/DailyDigest
./interactive_digest.sh
```

그러면 이런 메뉴가 나타납니다:

```
╔════════════════════════════════════════╗
║     DailyDigest Interactive Helper    ║
╚════════════════════════════════════════╝

📅 Date: 2026-02-05

What would you like to do?

  1) 📧 Collect emails from WORK account
  2) 📧 Collect emails from PERSONAL account
  3) 📧 Collect from BOTH accounts (recommended)
  4) 📝 View current digest
  5) 📔 Save digest to Apple Notes
  6) ⚙️  Edit configuration
  7) 🔄 Run full automation
  8) ❌ Exit

Choose an option (1-8):
```

**추천 순서:**
1. 옵션 **3** 선택 → 양쪽 계정에서 이메일 수집
2. 옵션 **4** 선택 → 생성된 내용 확인
3. 옵션 **5** 선택 → Apple Notes에 저장

---

## 📧 Apple Notes 직접 저장하기

이미 digest 파일이 있다면:

```bash
cd ~/Desktop/AI_projects/Daily_UX_summary/DailyDigest
./save_digest_to_notes.sh
```

특정 날짜의 digest 저장:

```bash
./save_digest_to_notes.sh digests/digest_2026-02-04.md
```

---

## ⚙️ 설정 변경하기

### config.json 편집

터미널에서:

```bash
cd ~/Desktop/AI_projects/Daily_UX_summary/DailyDigest
open -a TextEdit config.json
```

또는 interactive 메뉴에서 옵션 **6** 선택

### 주요 설정 항목

#### 1. 추적할 발신자 변경

```json
"senders": [
  "info@baymard.com",
  "noreply@medium.com",
  "inspirex@maily.so",
  "여기에-더-추가@email.com"
]
```

모든 발신자 허용하려면:
```json
"senders": []
```

#### 2. 검색 키워드 추가

```json
"keywords": [
  "design",
  "UX",
  "UI",
  "새로운-키워드"
]
```

#### 3. 시간 범위 변경

```json
"time_range_hours": 24    // 지난 24시간
"time_range_hours": 48    // 지난 2일
"time_range_hours": 168   // 지난 1주일
```

---

## 📱 Apple Notes 확인

저장 후:

1. **Notes 앱** 열기 (자동으로 열림)
2. 왼쪽 사이드바에서 **"디자인 업무"** 폴더 찾기
3. **"Design Digest - [날짜]"** 노트 확인

---

## 🔄 Gmail 계정 전환

### Work 계정으로 전환

```bash
~/.gmail-mcp-work/switch-to-work.sh
```

### Personal 계정으로 전환

```bash
~/.gmail-mcp-personal/switch-to-personal.sh
```

### 현재 활성 계정 확인

```bash
readlink ~/.gmail-mcp
```

결과:
- `/Users/ethanpark/.gmail-mcp-work` → Work 계정 활성
- `/Users/ethanpark/.gmail-mcp-personal` → Personal 계정 활성

---

## 🛠️ 문제 해결

### Q: Digest 파일이 생성되지 않아요

**A:** 먼저 템플릿을 생성하세요:

```bash
cd ~/Desktop/AI_projects/Daily_UX_summary/DailyDigest
./run_complete_digest.sh
```

옵션 1을 선택하면 템플릿이 생성됩니다.

### Q: Apple Notes에 저장이 안 돼요

**A:** 다음을 확인하세요:

1. Notes 앱 실행 중인지 확인
2. "디자인 업무" 폴더 존재하는지 확인
3. 수동 테스트:

```bash
./save_to_apple_notes.sh "테스트" "테스트 내용입니다"
```

### Q: Gmail 계정이 작동하지 않아요

**A:** 계정 재인증:

```bash
# Work 계정
cd ~/.gmail-mcp-work
npx @gongrzhe/server-gmail-autoauth-mcp auth

# Personal 계정
cd ~/.gmail-mcp-personal
npx @gongrzhe/server-gmail-autoauth-mcp auth
```

### Q: 이메일을 찾을 수 없어요

**A:** config.json 확인:

1. 발신자 이메일 주소가 정확한지 확인
2. 키워드가 너무 제한적이지 않은지 확인
3. 모든 이메일 검색하려면 `senders`를 `[]`로 설정

---

## 📂 파일 구조

```
DailyDigest/
├── config.json                    # ⚙️  설정 파일
├── interactive_digest.sh          # 🌟 메인 메뉴 (여기서 시작!)
├── save_digest_to_notes.sh        # 📝 Apple Notes 저장
├── save_to_apple_notes.sh         # 📝 범용 Notes 저장
├── run_complete_digest.sh         # 🔄 완전 자동화
└── digests/                       # 📁 생성된 digest 저장
    └── digest_YYYY-MM-DD.md
```

---

## 🎯 빠른 참조

### 매일 사용하는 명령어

```bash
# 1. DailyDigest 폴더로 이동
cd ~/Desktop/AI_projects/Daily_UX_summary/DailyDigest

# 2. 인터랙티브 메뉴 실행
./interactive_digest.sh

# 3. 옵션 3 → 5 선택
```

### 직접 Apple Notes에 저장

```bash
cd ~/Desktop/AI_projects/Daily_UX_summary/DailyDigest
./save_digest_to_notes.sh
```

### 설정 변경

```bash
open -a TextEdit ~/Desktop/AI_projects/Daily_UX_summary/DailyDigest/config.json
```

---

## 🤖 매일 자동 실행 (선택사항)

매일 오전 9시에 자동 실행하려면:

```bash
crontab -e
```

다음 줄 추가:
```
0 9 * * * cd ~/Desktop/AI_projects/Daily_UX_summary/DailyDigest && ./run_complete_digest.sh
```

---

## 💡 팁

1. **첫 실행 시**: interactive_digest.sh의 옵션 3 사용
2. **설정 변경 후**: 항상 저장하고 터미널 새로고침
3. **중복 노트 걱정 없음**: 같은 날짜는 자동으로 업데이트됨
4. **Claude Code 사용**: 더 상세한 이메일 분석 가능

---

## 📞 도움이 필요하면

1. `README.md` 파일 확인
2. 각 스크립트는 `--help` 또는 인자 없이 실행하면 사용법 표시
3. 문제 발생 시 에러 메시지 복사해서 Claude에게 문의

---

**🎉 이제 코딩 지식 없이도 완전 자동화된 디자인 뉴스레터를 사용할 수 있습니다!**

*Last updated: 2026-02-05*
