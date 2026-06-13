#!/usr/bin/env bash

set -u

NOTEBOOK_DIR="/home/HwHiAiUser/samples/notebooks"
ROS_PROJECT_ROOT="/home/HwHiAiUser/E2ESamples/src/E2E-Sample/ros2_robot_arm"
ROS_SETUP="/opt/ros/humble/setup.bash"
WS_SETUP="/home/HwHiAiUser/E2ESamples/src/E2E-Sample/ros2_robot_arm/ros2_ws/install/setup.bash"

echo "[INFO] Checking Atlas-side paths"
for path in "$NOTEBOOK_DIR" "$ROS_PROJECT_ROOT" "$ROS_SETUP" "$WS_SETUP"; do
  if [ -e "$path" ]; then
    echo "[OK] Found: $path"
  else
    echo "[MISS] Missing: $path"
  fi
done

if [ -f "$ROS_SETUP" ]; then
  # shellcheck disable=SC1091
  source "$ROS_SETUP"
else
  echo "[WARN] Cannot source ROS setup"
fi

if [ -f "$WS_SETUP" ]; then
  # shellcheck disable=SC1091
  source "$WS_SETUP"
else
  echo "[WARN] Cannot source workspace setup"
fi

if command -v ros2 >/dev/null 2>&1; then
  echo "[OK] ros2 command is available"
  echo "[INFO] Listing services that match trial"
  ros2 service list 2>/dev/null | grep trial || echo "[WARN] /trial_service not found right now"
else
  echo "[MISS] ros2 command is not available"
fi

MODEL_CANDIDATES=(
  "$ROS_PROJECT_ROOT/yolov5s_bs1.om"
  "$NOTEBOOK_DIR/yolov5s_bs1.om"
)

echo "[INFO] Checking common model locations"
for path in "${MODEL_CANDIDATES[@]}"; do
  if [ -f "$path" ]; then
    echo "[OK] Found model candidate: $path"
  else
    echo "[MISS] Model not found here: $path"
  fi
done
