#!/usr/bin/env python3
"""
DailyDigest Agent
Collects design-related emails from multiple Gmail accounts and creates a summary in Notion
"""

import json
import os
import re
import subprocess
import urllib.request
import urllib.error
from datetime import datetime, timedelta
import sys

class DailyDigest:
    def __init__(self, config_path="config.json"):
        with open(config_path, 'r') as f:
            self.config = json.load(f)
        self.today = datetime.now().strftime(self.config['notion']['title_format'])
        self._load_notion_credentials()

    def create_claude_prompt(self):
        """Create prompt for Claude Code to process emails from both accounts simultaneously"""
        senders = ", ".join(self.config['email_filters']['senders'])
        keywords = ", ".join(self.config['email_filters']['keywords'])
        hours = self.config['email_filters']['time_range_hours']
        freedium_prefix = self.config['medium']['freedium_prefix']

        # Build account info for prompt
        accounts_info = []
        for acct in self.config['gmail_accounts']:
            accounts_info.append(f"  - **{acct['name'].title()}** ({acct['email']}): use `mcp__gmail_{acct['mcp_server'].replace('-', '_')}__search_emails` and `mcp__gmail_{acct['mcp_server'].replace('-', '_')}__read_email`")

        accounts_text = "\n".join(accounts_info)

        prompt = f"""
Please help me create a daily digest of design-related emails.

## Gmail Accounts (search BOTH simultaneously)
{accounts_text}

## Step 1: Search emails from the last {hours} hours
Search criteria:
- From: {senders} (or any design-related sender)
- Keywords: {keywords}

## Step 2: For each email found
- Read the FULL email content carefully
- Extract ALL URLs mentioned in the email

## Step 3: Visit linked content
- For **Medium URLs**: Use Playwright MCP (`browser_navigate` + `browser_snapshot`) to read paywalled articles
  - Fallback: Use WebFetch with Freedium proxy: `{freedium_prefix}` + original URL
- For **all other URLs**: Use WebFetch to visit and read the content

## Step 4: Write a COMPREHENSIVE summary (up to 500 words per email) that synthesizes:
- Main topic and context from the email
- **Key insights from EACH linked article/page** (summarize each link's content)
- Research findings, statistics, and data points mentioned
- Case studies or real-world examples
- Practical methodologies or frameworks introduced
- Tools or resources recommended
- Action items and implementation tips

## Step 5: Output format

## Design Updates - {self.today}

### [Work/Personal] Email from [Sender] - [Subject]
**Received:** [Time]
**Source:** [sender email] → [recipient email]
**Summary:** [Comprehensive 300-500 word summary synthesizing email AND all linked content]
**Links:**
- [Link title](URL): [Brief description of what this link covers]

### For emails containing MULTIPLE articles (e.g. Medium Daily Digest):
Use this sub-article format — EACH article MUST have its own **Link:** line:

### Highlight N: "[Article Title]"
**Author:** [Author name] | [read time] | [claps/engagement]
**Link:** [Article Title](https://medium.com/actual-article-url)
[2-3 paragraph summary of this specific article]

### 기타 주목할 아티클:
- [Article Title](URL) (Author, Publication) — [Brief 1-line summary]

[Continue for each email...]

## CRITICAL REQUIREMENTS
- You MUST search BOTH Gmail accounts (work and personal)
- You MUST visit and read EVERY link in the email before writing the summary
- For Medium links, use Playwright first, then Freedium proxy as fallback
- **EVERY article/highlight MUST include a clickable link (URL) to the original source**
- For Medium digest emails, extract the actual article URL for EACH article mentioned
- The summary should synthesize information from the email AND all linked content
- Include specific details, numbers, and examples from the linked articles
- The reader should get comprehensive value without needing to visit the original links

Output the summary in markdown format.
"""
        return prompt

    def _load_notion_credentials(self):
        """Load Notion API credentials from .notion_credentials file."""
        creds_path = os.path.join(os.path.dirname(os.path.abspath(__file__)), '.notion_credentials')
        self.notion_api_key = None
        self.notion_page_id = self.config['notion']['page_id']
        if os.path.exists(creds_path):
            with open(creds_path, 'r') as f:
                for line in f:
                    line = line.strip()
                    if line.startswith('NOTION_API_KEY='):
                        self.notion_api_key = line.split('=', 1)[1]
                    elif line.startswith('NOTION_PAGE_ID='):
                        self.notion_page_id = line.split('=', 1)[1]

    def save_to_notion(self, content):
        """Save content to Notion via save_to_notion.sh shell script."""
        script_dir = os.path.dirname(os.path.abspath(__file__))
        script_path = os.path.join(script_dir, 'save_to_notion.sh')

        # Write content to a temp file and pass it to the script
        import tempfile
        with tempfile.NamedTemporaryFile(mode='w', suffix='.md', delete=False, encoding='utf-8') as tmp:
            tmp.write(content)
            tmp_path = tmp.name

        try:
            result = subprocess.run([script_path, tmp_path], check=True, capture_output=True, text=True)
            print(result.stdout)
            print(f"Saved to Notion: Daily Digest → {self.today}")
            return True
        except subprocess.CalledProcessError as e:
            print(f"Failed to save to Notion: {e}")
            if e.stderr:
                print(e.stderr)
            return False
        finally:
            os.unlink(tmp_path)

    def run(self):
        """Run the daily digest process"""
        print(f"Starting DailyDigest for {self.today}")
        print("=" * 50)

        # Display accounts that will be searched
        for account in self.config['gmail_accounts']:
            print(f"  Account: {account['name']} ({account['email']}) via {account['mcp_server']}")

        # Display instructions for user
        print("\n" + "=" * 50)
        print("Next steps:")
        print("1. Start Claude Code: claude")
        print("2. Use this prompt:")
        print(self.create_claude_prompt())
        print("\n3. Copy the markdown output from Claude")
        print("4. Run: python daily_digest.py --save '[paste content here]'")
        print("   (Saves to Notion → Daily Digest)")


if __name__ == "__main__":
    digest = DailyDigest()

    if len(sys.argv) > 1 and sys.argv[1] == "--save":
        # Save mode: save provided content to Notion
        content = sys.argv[2] if len(sys.argv) > 2 else ""
        if content:
            digest.save_to_notion(content)
        else:
            print("Error: No content provided")
    else:
        # Normal mode: prepare for digest
        digest.run()
