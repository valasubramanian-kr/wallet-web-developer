/jira-to-github
    - Asking "Proceed to context exploration? (Y/n)" 

/pull

    Bash command     
    mkdir -p
    "/Users/thw6774/Documents/repos/hosted-payment-page/workflow/jira-to-github/19564/attachments"
    Create workflow directory structure

    Create file
    workflow/jira-to-github/19564/target-repo.md

    **profile**: N/A

     Bash command
   echo "Checking Atlassian credentials..."                                                               
   if [ -z "$ATLASSIAN_EMAIL" ] || [ -z "$ATLASSIAN_API_TOKEN" ]; then                                    
     echo "CREDENTIALS_NOT_SET"
   else
     echo "CREDENTIALS_SET"
   fi
   Check if Atlassian credentials are configured

   Bash command
   mkdir -p 
   /Users/thw6774/Documents/repos/hosted-payment-page/workflow/jira-to-github/19564/errors.log
   Create directory structure and log credential error

   Bash command
   create current-issue.md?

/explore
    - Fix error: ask-user-question
    - ROVO Search of Keyworkds??
    - Figma: Should explicitly capture visual hierarchy and section ordering from Figma designs
    - Add a checklist item: "Document component placement order from design files"

/plan
    - implementation-plan.md contains Code snippets
    - Fix: Error: InputValidationError: Task failed due to the following issue:
        The required parameter `subagent_type` is missing
    - When design files are available, verify visual layout details before making assumptions
    - Don't infer ordering from patterns alone - check the source of truth
    - Ask permission to save Architectural Options into tmp folder before presenting it to user

/review

/branch
    - If user is on non main branch, ask user a question to continue with current branch or create a new branch

/code

/test

/validate
    Bash command
    tail -200 /tmp/test-results.txt | grep -E "Test Suites:|Tests:|Snapshots:|Time:|PASS|FAIL" | tail -20     
    Get test summary from results  
    Do you want to proceed?                            
        1. Yes
        ❯ 2. Yes, allow reading from tmp/ from this project
        3. No

        

/push 
    - Ask User permission for Bash commands git add, commit, push
    - Ask User permission for  Tool Use - Search pull request, Open new pull req
    - think of stage all changes, use temp folder for workflow md files