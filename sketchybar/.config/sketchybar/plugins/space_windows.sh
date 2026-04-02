#!/usr/bin/env bash

source "$CONFIG_DIR/colors.sh"

reload_workspace_icon() {
  # echo "reload_workspace_icon $@"

  workspace=$(echo "$@" | awk -F'.' '{print $1}')
  monitor=$(echo "$@" | awk -F'.' '{print $2}')

  apps=$(aerospace list-windows --workspace "$workspace" | awk -F'|' '{gsub(/^ *| *$/, "", $2); print $2}')
  icon_strip=" "
  if [ "${apps}" != "" ]; then
    while read -r app
    do
      icon_strip+=" $($CONFIG_DIR/plugins/icon_map.sh "$app")"
    done <<< "${apps}"
  else
    icon_strip=" —"
  fi

  sketchybar --animate sin 10 --set space.$workspace.$monitor label="$icon_strip"
}

if [ "$SENDER" = "aerospace_workspace_change" ]; then
  # echo "aerospace_workspace_change"
  # echo "sender" $NAME
  all_workspaces=$(aerospace list-workspaces --all | awk '{print $1}')
  all_monitors=$(aerospace list-monitors | awk '{print $1}')
  current_workspace=$(aerospace list-workspaces --focused | awk '{print $1}')

  # clear highlight
  for workspace in $all_workspaces; do
    for monitor in $all_monitors; do
      if [ "$workspace" != "$current_workspace" ]; then
        sketchybar --set space.$workspace.$monitor icon.highlight=false \
                          label.highlight=false \
                          background.border_color=$BACKGROUND_2
      fi
      if [ "$workspace" = "$current_workspace" ]; then
        sketchybar --set space.$workspace.$monitor icon.highlight=true \
                              label.highlight=true \
                              background.border_color=$GREY
      fi
      reload_workspace_icon "$workspace.$monitor"
    done
    
  done

fi
