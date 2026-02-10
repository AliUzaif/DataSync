#!/bin/bash
REGION="eu-central-1"
# Exact Task Numbers
 
TASK_NUMBERS=(
750 758 785 527 654 728 754 778 792 807
552 563 574 586 621 632 677 688 699 710
725 726 729 730 735 736 737 738 739 740
741 744 745 746 747 751 753 755 756 761
773 781 781 781 787 789 795 797 801 802
808 809 811 812 813 814 815 817 530 533
536 550 553 554 557 559 560 565 566 569
570 575 576 577 578 581 582 584 585 588
589 592 593 594 595 599 601 604 605 606
607 608 612 613 614 615
)
echo "Fetching DataSync tasks from region: $REGION"
 
ALL_TASKS=$(aws datasync list-tasks --region "$REGION")
for num in "${TASK_NUMBERS[@]}"; do
 
    TASK_NAME="datasync-prod-task-$num"
    echo "----------------------------------------"
 
    echo "Looking for task: $TASK_NAME"
    # Find exact match only
 
    TASK_ARN=$(echo "$ALL_TASKS" | jq -r --arg NAME "$TASK_NAME" '.Tasks[] | select(.Name == $NAME) | .TaskArn')
    if [ -z "$TASK_ARN" ]; then
 
        echo "❌ Task not found: $TASK_NAME"
 
        continue
 
    fi
    echo "Found Task ARN: $TASK_ARN"
 
    echo "Deleting task: $TASK_NAME"
    # Delete each task separately
 
    aws datasync delete-task --task-arn "$TASK_ARN" --region "$REGION"
    if [ $? -eq 0 ]; then
 
        echo "✅ Successfully deleted: $TASK_NAME"
 
    else
 
        echo "❌ Failed to delete: $TASK_NAME"
 
    fi
 
done
echo "----------------------------------------"
 
echo "All tasks processed."