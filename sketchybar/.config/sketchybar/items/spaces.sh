#!/bin/sh

sketchybar --add event aerospace_workspace_change

workspaces=$(aerospace list-workspaces --all)
monitors=$(aerospace list-monitors | awk '{print $1}')

for workspace in $workspaces; do
    echo "Processing workspace: $workspace"
    sid=$workspace

    for monitor in $monitors; do
        space=(
          space="$sid"
          icon="$sid"
          icon.highlight_color=$RED
          icon.padding_left=10
          icon.padding_right=10
          display=$monitor
          padding_left=2
          padding_right=2
          label.padding_right=20  # Fixed typo
          label.color=$GREY
          label.highlight_color=$WHITE
          label.font="sketchybar-app-font:Regular:16.0"
          label.y_offset=-1
          background.color=$BACKGROUND_1
          background.border_color=$BACKGROUND_2
          script="$PLUGIN_DIR/space.sh"
        )

        # Add and configure space in sketchybar
        sketchybar --add space space.$sid.$monitor left \
                   --set space.$sid.$monitor "${space[@]}" \
                   --subscribe space.$sid.$monitor mouse.clicked || {
            echo "Error: Failed to configure space.$sid.$monitor"
            continue

        }

        # Get application icons
        apps=$(aerospace list-windows --workspace $sid | awk -F'|' '{gsub(/^ *| *$/, "", $2); print $2}')
        icon_strip=" "
        if [ "${apps}" != "" ]; then
          while read -r app; do
            if [ -x "$CONFIG_DIR/plugins/icon_map.sh" ]; then
              icon=$($CONFIG_DIR/plugins/icon_map.sh "$app" 2>/dev/null)
              [ -n "$icon" ] && icon_strip+=" $icon" || icon_strip+=" ?"
            else
              echo "Error: icon_map.sh not found or not executable"
              icon_strip+=" ?"
            fi
          done <<< "${apps}"
        else
          icon_strip=" —"
        fi

        # Set label for the correct space ID
        sketchybar --set space.$sid.$monitor label="$icon_strip" || {
          echo "Error: Failed to set label for space.$sid.$monitor"
        }
    done
done

space_creator=(
  icon=􀆊
  icon.font="$FONT:Heavy:16.0"
  padding_left=10
  padding_right=8
  label.drawing=off
  display=active
  script="$PLUGIN_DIR/space_windows.sh"
  icon.color=$RED
)

sketchybar --add item space_creator left               \
           --set space_creator "${space_creator[@]}"   \
           --subscribe space_creator aerospace_workspace_change

