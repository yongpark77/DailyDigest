# DailyDigest 최종 사용 가이드 📧→📱

## ✅ 모든 설정 완료!

---

## 🚀 매일 사용하는 방법

### 방법 1: 인터랙티브 메뉴 (추천)

```bash
cd ~/Desktop/AI_projects/Daily_UX_summary/DailyDigest
./interactive_digest.sh
```

**메뉴에서:**
- **옵션 3**: 양쪽 Gmail 계정 (Work + Personal) 이메일 수집
- **옵션 5**: Apple Notes에 저장

---

### 방법 2: 직접 저장

이미 digest 파일이 있다면:

```bash
cd ~/Desktop/AI_projects/Daily_UX_summary/DailyDigest
./save_digest_to_notes.sh
```

**자동으로:**
1. HTML 파일 생성
2. Safari에서 HTML 열림
3. 안내 메시지 표시

**수동으로:**
1. Safari에서 전체 선택 (Cmd + A)
2. 복사 (Cmd + C)
3. Apple Notes 열기
4. '디자인 업무' 폴더 선택
5. 새 노트 생성 (Cmd + N)
6. 제목: YYYY-MM-DD 입력
7. 붙여넣기 (Cmd + V)

---

## 📱 Apple Notes 결과

### ✅ 적용된 포맷팅

- **제목**: 크고 굵게 (24px)
- **섹션 헤더**: 굵게 (16px) - 📊 개요, 💼 Work, 👤 Personal
- **이메일 제목**: 굵게
- **이메일 주소**: 주황색 클릭 가능한 링크
- **URL**: 파란색 클릭 가능한 하이퍼링크
- **줄바꿈 및 여백**: 가독성 최적화

### 📂 저장 위치

```
Apple Notes
  └── 디자인 업무
      └── 2026-02-05 (날짜만 표시)
```

---

## ⚙️ 설정

### Gmail 계정 전환

```bash
# Work 계정
~/.gmail-mcp-work/switch-to-work.sh

# Personal 계정
~/.gmail-mcp-personal/switch-to-personal.sh

# 현재 활성 계정 확인
readlink ~/.gmail-mcp
```

### 이메일 필터 설정

```bash
open -a TextEdit ~/Desktop/AI_projects/Daily_UX_summary/DailyDigest/config.json
```

**현재 설정:**
- **발신자**: info@baymard.com, noreply@medium.com, inspirex@maily.so, lenny+how-i-ai@substack.com
- **키워드**: inspireX, medium, daily digest, UX, UI, prototype, AI, sketch
- **시간 범위**: 24시간

---

## 📋 빠른 명령어

```bash
# DailyDigest 폴더로 이동
cd ~/Desktop/AI_projects/Daily_UX_summary/DailyDigest

# 인터랙티브 메뉴
./interactive_digest.sh

# 직접 저장
./save_digest_to_notes.sh

# 설정 편집
open -a TextEdit config.json
```

---

## 💡 사용 팁

1. **매일 아침 실행**: 하루를 시작하기 전에 어제의 디자인 업데이트 확인
2. **Apple Notes 검색**: Notes 앱에서 특정 키워드로 검색 가능
3. **링크 나중에 읽기**: 관심있는 링크만 클릭하여 자세히 읽기
4. **HTML 파일 보관**: `digests/digest_YYYY-MM-DD.html` 파일이 백업으로 저장됨

---

## 🛠️ 문제 해결

### Q: Safari가 열리지 않아요

**A:** 수동으로 HTML 파일 열기:
```bash
open -a Safari ~/Desktop/AI_projects/Daily_UX_summary/DailyDigest/digests/digest_2026-02-05.html
```

### Q: 링크가 클릭되지 않아요

**A:** Safari에서 복사할 때 전체 선택(Cmd+A) 후 복사(Cmd+C)했는지 확인하세요.

### Q: 포맷팅이 사라졌어요

**A:** Apple Notes에 **붙여넣기(Cmd+V)**로 붙여넣었는지 확인하세요. "붙여넣고 스타일 일치"를 사용하면 포맷팅이 사라집니다.

### Q: 이메일을 찾을 수 없어요

**A:** config.json 확인:
```bash
open -a TextEdit ~/Desktop/AI_projects/Daily_UX_summary/DailyDigest/config.json
```
- 발신자 이메일 주소가 정확한지 확인
- 모든 이메일 검색하려면 `"senders": []`로 설정

---

## 📁 프로젝트 구조

```
DailyDigest/
├── config.json                    # ⚙️  설정 파일
├── interactive_digest.sh          # 🌟 메인 메뉴
├── save_digest_to_notes.sh        # 📱 Apple Notes 저장
├── digests/                       # 📁 생성된 파일들
│   ├── digest_YYYY-MM-DD.md       # 원본 마크다운
│   └── digest_YYYY-MM-DD.html     # 포맷된 HTML
├── README.md                      # 전체 문서
├── USAGE_GUIDE.md                 # 상세 가이드
└── QUICK_START.md                 # 빠른 시작
```

---

## 🎯 매일 루틴

```bash
# 1단계: 프로젝트 폴더로 이동
cd ~/Desktop/AI_projects/Daily_UX_summary/DailyDigest

# 2단계: 인터랙티브 메뉴 실행
./interactive_digest.sh

# 3단계: 옵션 선택
# → 3번: 이메일 수집
# → 5번: Apple Notes 저장

# 4단계: Safari에서 복사 & Notes에 붙여넣기
# → Cmd+A (전체 선택)
# → Cmd+C (복사)
# → Notes 앱 열기
# → Cmd+N (새 노트)
# → 제목 입력
# → Cmd+V (붙여넣기)
```

---

## ✨ 완성!

**이제 매일 아침 한 번의 명령으로 모든 디자인 관련 이메일을 깔끔하게 정리된 Apple Notes로 받아볼 수 있습니다!**

- ✅ 줄바꿈 및 여백
- ✅ 텍스트 크기 및 굵기
- ✅ 클릭 가능한 하이퍼링크 (이메일 & URL)
- ✅ 이모지 아이콘
- ✅ 가독성 최적화

---

**📞 추가 질문이나 문제가 있으면 언제든 말씀하세요!**

*Last updated: 2026-02-05*
