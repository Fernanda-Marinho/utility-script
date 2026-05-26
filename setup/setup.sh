#!/bin/bash

# HOW TO RUN:
# chmod +x setup.sh
# ./setup.sh

GREEN='\033[1;32m'
BLUE='\033[1;34m'
CYAN='\033[1;36m'
YELLOW='\033[1;33m'
NC='\033[0m' 

LOG_FILE="setup_log_$(date +%d_%m_%Y_%H_%M_%S).txt"
echo "=== INSTALLATION LOG - $(date +'%d/%m/%Y %H:%M:%S') ===" > "$LOG_FILE"

COMMAND_LINES=(
    "sudo snap install --classic code"
    "sudo apt install -y git"
    "sudo apt install -y gh"
    "sudo apt install -y octave"
    "sudo apt install -y build-essential"
    "sudo apt install -y konsole"
    "sudo apt install -y okular"
    # add more install commands here 
)


TOTAL_STEPS=$((${#COMMAND_LINES[@]} + 2))
CURRENT_STEP=0

update_console() {
    local message=$1
    local current=$2
    local total=$3
    
    local width=40
    local percentage=$((current * 100 / total))
    local filled=$((width * current / total))
    local empty=$((width - filled))
    
    printf "\033[2A\033[K"
    echo -e "${CYAN}--> [$current/$total] ${message}${NC}"
    
    printf "\033[K${BLUE}Progress: [${NC}${GREEN}"
    
    if [ "$filled" -gt 0 ]; then
        printf "%${filled}s" | tr ' ' '#'
    fi
    
    printf "${NC}"
    
    if [ "$empty" -gt 0 ]; then
        printf "%${empty}s" | tr ' ' '-'
    fi
    
    printf "${BLUE}] %d%%${NC}\n" "$percentage"
}

clear
echo -e "${GREEN}Starting script...${NC}"
echo -e "The detailed logs are in: ${YELLOW}${LOG_FILE}${NC}\n"

echo ""
echo ""

update_console "Preparing..." $CURRENT_STEP $TOTAL_STEPS

CURRENT_STEP=$((CURRENT_STEP + 1))
update_console "Updating packages (apt update)..." $CURRENT_STEP $TOTAL_STEPS

echo -e "\n\n=== [$CURRENT_STEP] apt update ===" >> "$LOG_FILE"
sudo apt update -y >> "$LOG_FILE" 2>&1

CURRENT_STEP=$((CURRENT_STEP + 1))
update_console "Upgrading packages (apt upgrade)..." $CURRENT_STEP $TOTAL_STEPS

echo -e "\n\n=== [$CURRENT_STEP] apt upgrade ===" >> "$LOG_FILE"
sudo apt upgrade -y >> "$LOG_FILE" 2>&1

for command in "${COMMAND_LINES[@]}"; do
    CURRENT_STEP=$((CURRENT_STEP + 1))

    # catch missing -y for apt commands 
    if [[ "$command" == *"apt "* ]] || [[ "$command" == *"apt-get "* ]]; then
        if [[ "$command" != *"-y"* ]] && [[ "$command" != *"--assume-yes"* ]]; then
            command="${command/install/install -y}"
            command="${command/remove/remove -y}" 
        fi
    fi
    
    short_cmd=$(echo "$command" | cut -c 1-50)
    if [ "${#command}" -gt 50 ]; then short_cmd="${short_cmd}..."; fi
    
    update_console "Executing: $short_cmd" $CURRENT_STEP $TOTAL_STEPS
    
    echo -e "\n\n=== [$CURRENT_STEP] $command ===" >> "$LOG_FILE"
    
    bash -c "$command" >> "$LOG_FILE" 2>&1
done


echo -e "\n${GREEN}✔ Installation finished!${NC}"
echo -e "Verify the log file."