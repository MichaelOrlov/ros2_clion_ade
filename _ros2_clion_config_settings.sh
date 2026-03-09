#!/usr/bin/env bash

## A script to configure CLion IDE for ROS 2 development
## It installs necessary plugins, disables unnecessary plugins, updates icon paths, and sets
# default browser

set -e

if [[  -n "$DEBUG" ]]; then
  set -x
fi

function update_icon_paths() {
    application_config_dir=$1
    ## Update icon paths in settingsRepository customization.xml if it exists
    if [[ -f "$application_config_dir/settingsRepository/repository/customization.xml" ]]; then
        # shellcheck disable=SC2016
        sed -i 's?\$APPLICATION_CONFIG_DIR\$?'"$application_config_dir"'?' "$application_config_dir/settingsRepository/repository/customization.xml"
    else
        echo "Can't update icons path in settingsRepository. The $application_config_dir/settingsRepository/repository/customization.xml doesn't exist."
    fi
}

function install_plugins() {
    application_local_dir=$1
    application_config_dir=$2

    ## Install Settings Repository plugin to sync settings with remote repo
    if [[ -d "$application_local_dir/settingsRepository" ]]; then
        echo "Settings Repository plugin already installed"
    else
        echo "Installing Settings Repository plugin"
        clion installPlugins org.jetbrains.settingsRepository
    fi

    ## Install Awesome Console plugin for hyperlinks in build output
    if compgen -G "$application_local_dir/intellij-awesome-console*.jar" > /dev/null; then
        echo "Awesome Console plugin already installed"
    else
        echo "Installing Awsome Console plugin"
        clion installPlugins awesome.console
    fi

    ## Install Classic UI plugin
    if [[ -d "$application_local_dir/classic-ui" ]]; then
        echo "Classic UI plugin already installed"
    else
        echo "Installing Classic UI plugin"
        clion installPlugins com.intellij.classic.ui
    fi
}

function disable_basel_plugin() {
     application_local_dir=$1
     application_config_dir=$2
     ## Disable Bazel plugin if installed
      if [[ -d "$application_local_dir/clwb" ]]; then
          if grep -Fxq "com.google.idea.bazel.clwb" "$application_config_dir/disabled_plugins.txt"; then
              echo "Bazel plugin already disabled"
          else
              echo "Disabling Bazel plugin"
              echo "com.google.idea.bazel.clwb" >> "$application_config_dir/disabled_plugins.txt"
          fi
      else
          echo "Bazel plugin is not installed"
      fi
}

function disable_plugins_on_first_run() {
    ## Disable plugins on first run
    ## Assumes disabled_plugins.txt does not exist at first run
    ## If all plugins are re-enabled, assumes disabled_plugins.txt still exists

    application_config_dir=$1

    list_of_disabled_plugins=(
      AngularJS
      JSIntentionPowerPack
      JavaScriptDebugger
      Karma
      NodeJS
      PerforceDirectPlugin
      Subversion
      com.deadlock.scsyntax
      com.google.idea.bazel.clwb
      com.intellij.clion.meson
      com.intellij.ja
      com.intellij.ko
      com.intellij.lang.qml
      com.intellij.plugins.webcomponents
      com.intellij.qt
      com.intellij.tasks
      com.intellij.tasks.timeTracking
      com.intellij.zh
      com.jetbrains.space
      hg4idea
      intellij.nextjs
      intellij.prettierJS
      intellij.vitejs
      intellij.webpack
      org.intellij.qodana
      org.jetbrains.plugins.clion.test.boost
      org.jetbrains.plugins.clion.test.catch
      org.jetbrains.plugins.clion.test.doctest
      org.jetbrains.plugins.less
      org.jetbrains.plugins.node-remote-interpreter
      org.jetbrains.plugins.sass
      org.jetbrains.plugins.vue
      tslint
    )

    if [[ ! -f "$application_config_dir/disabled_plugins.txt" ]]; then
        mkdir -p "$application_config_dir"

        for i in "${list_of_disabled_plugins[@]}"
        do
            echo "Disabling $i plugin - to use, please enable in Settings and configure if needed"
            echo "$i" >> "$application_config_dir/disabled_plugins.txt"
        done
    fi
}

function disable_settings_repo_sync_prompt() {
    ## Disable settings repository sync prompt if settingsRepository exists
    application_config_dir=$1
    if [[ -d "$application_config_dir/settingsRepository" ]]; then
        echo -e "{\n    \"autoSync\": false\n}\n" > "$application_config_dir/settingsRepository/config.json"
    fi
}

detect_clion_major_version() {
    clion_major_ver=$(clion.sh --version | awk '$1 ~ /CLion/  {split($2, ver, "."); print ver[1]"."ver[2]}')
    echo $clion_major_ver
}

## Main script starts here
major_clion_version=$(detect_clion_major_version)

clion_config_dir=$HOME/.config/JetBrains/CLion$major_clion_version
clion_local_dir=$HOME/.local/share/JetBrains/CLion$major_clion_version

echo "CLion config directory is: $clion_config_dir"
echo "CLion local directory is: $clion_local_dir"

## If $clion_config_dir exists, then CLion has been run at least once
if [ -d "$clion_config_dir" ]; then
  ## NOTE: The `disable_plugins_on_first_run` should run before install_plugins, since
  ## install_plugins will create the disabled_plugins.txt file if it doesn't exist.
    disable_plugins_on_first_run "$clion_config_dir"
    install_plugins "$clion_local_dir" "$clion_config_dir"

    disable_basel_plugin "$clion_local_dir" "$clion_config_dir"
    disable_settings_repo_sync_prompt "$clion_config_dir"
    update_icon_paths "$clion_config_dir"
else
    echo ""
    echo "This is first time CLion is starting after update to a new version"
    echo "Once CLion has fully started, please close it and re-run 'ros2_clion' again to apply ROS 2 specific settings"
    echo "Please be patient the first CLion start can take longer than you would expect."
    echo "Please wait at least a couple minutes until it will start."
    read -n 1 -s -r -p "Press any key to continue..."
fi
