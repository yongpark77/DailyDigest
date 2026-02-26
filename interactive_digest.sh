#!/bin/bash
# Interactive DailyDigest Helper
# Step-by-step guide for creating daily digest

set -e

SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"
cd "$SCRIPT_DIR"

TODAY=$(date +"%Y-%m-%d")

# Colors
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m' # No Color

clear
echo -e "${BLUE}╔════════════════════════════════════════╗${NC}"
echo -e "${BLUE}║     DailyDigest Interactive Helper    ║${NC}"
echo -e "${BLUE}╚════════════════════════════════════════╝${NC}"
echo ""
echo -e "Date: ${GREEN}${TODAY}${NC}"
echo -e "Gmail: ${GREEN}Work (epark@hiya.com) + Personal (ethan.ys.park@gmail.com)${NC}"
echo ""

# Menu
echo "What would you like to do?"
echo ""
echo "  1) Collect emails & create digest"
echo "  2) View current digest"
echo "  3) Save digest to Notion"
echo "  4) Edit configuration"
echo "  5) Run full automation"
echo "  6) Exit"
echo ""
read -p "Choose an option (1-6): " choice

case $choice in
    1)
        echo ""
        echo -e "${YELLOW}Launching Claude Code to search BOTH accounts...${NC}"
        echo ""
        echo -e "${GREEN}Gmail accounts:${NC}"
        echo "  - Work (epark@hiya.com) via gmail-work MCP server"
        echo "  - Personal (ethan.ys.park@gmail.com) via gmail-personal MCP server"
        echo ""
        echo "Claude will use this prompt:"
        echo ""
        echo -e "${BLUE}───────────────────────────────────────${NC}"
        cat << 'PROMPT'
Search BOTH my Gmail accounts for emails from the last 24 hours that contain design-related content.

## Gmail Accounts (use BOTH):
- **Work** (epark@hiya.com): use `mcp__gmail_work__search_emails` and `mcp__gmail_work__read_email`
- **Personal** (ethan.ys.park@gmail.com): use `mcp__gmail_personal__search_emails` and `mcp__gmail_personal__read_email`

## Search criteria:
- From: info@baymard.com, noreply@medium.com, inspirex@maily.so, lenny+how-i-ai@substack.com
- Keywords: design, UX, UI, user experience, interface, Figma, Sketch, prototype, wireframe, user research, usability, AI

## For each email found:
1. Show: [Work/Personal] [Sender] - [Subject] - [Time]
2. Read the FULL email content carefully
3. Extract ALL URLs mentioned in the email
4. Visit linked content:
   - **Medium URLs**: Use Playwright MCP (browser_navigate + browser_snapshot) to read paywalled articles
   - Fallback: Use WebFetch with Freedium proxy: https://freedium.cfd/ + original URL
   - **Other URLs**: Use WebFetch to visit and read the content
5. Write a COMPREHENSIVE summary (up to 500 words) that synthesizes:
   - Main topic and context from the email
   - Key insights from EACH linked article/page
   - Research findings, statistics, and data points
   - Case studies or real-world examples
   - Practical methodologies or frameworks
   - Tools or resources recommended
   - Action items and implementation tips
6. Include all original links at the end with brief descriptions

## Output format for multi-article emails (e.g. Medium Daily Digest):
Each article MUST include its own Link line:

### Highlight N: "[Article Title]"
**Author:** [Author] | [read time] | [claps]
**Link:** [Article Title](https://medium.com/actual-article-url)
[Summary paragraphs]

### 기타 주목할 아티클:
- [Article Title](URL) (Author, Publication) — [Brief summary]

CRITICAL REQUIREMENTS:
- You MUST search BOTH Gmail accounts
- You MUST visit and read EVERY link before writing the summary
- For Medium links, use Playwright first, then Freedium proxy as fallback
- **EVERY article/highlight MUST include a clickable link (URL) to the original source**
- For Medium digest emails, extract the actual article URL for EACH article mentioned
- Include specific details, numbers, and examples from linked articles
- The reader should get comprehensive value without visiting original links

Format the output as clean markdown.
PROMPT
        echo -e "${BLUE}───────────────────────────────────────${NC}"
        echo ""
        read -p "Press Enter when ready to start Claude Code..."
        claude
        ;;

    2)
        echo ""
        DIGEST_FILE="digests/digest_${TODAY}.md"
        if [ -f "$DIGEST_FILE" ]; then
            echo -e "${GREEN}Current digest:${NC}"
            echo ""
            cat "$DIGEST_FILE"
        else
            echo -e "${YELLOW}No digest found for today.${NC}"
            echo "Run option 1 to create one."
        fi
        echo ""
        read -p "Press Enter to continue..."
        ;;

    3)
        echo ""
        echo -e "${YELLOW}Saving to Notion...${NC}"
        echo ""

        DIGEST_FILE="digests/digest_${TODAY}.md"

        if [ ! -f "$DIGEST_FILE" ]; then
            echo -e "${RED}No digest file found: $DIGEST_FILE${NC}"
            echo ""
            echo "Run option 1 first to collect emails."
            echo ""
            read -p "Press Enter to continue..."
        else
            ./save_to_notion.sh "$DIGEST_FILE"
        fi
        ;;

    4)
        echo ""
        echo -e "${YELLOW}Opening configuration file...${NC}"
        ${EDITOR:-nano} config.json
        ;;

    5)
        echo ""
        echo -e "${YELLOW}Running full automation...${NC}"
        ./run_daily_digest_integrated.sh
        ;;

    6)
        echo ""
        echo "Goodbye!"
        exit 0
        ;;

    *)
        echo ""
        echo -e "${YELLOW}Invalid option. Please try again.${NC}"
        sleep 2
        exec "$0"
        ;;
esac

echo ""
read -p "Press Enter to return to menu..."
exec "$0"
