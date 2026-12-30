#!/system/bin/sh

# Small delay to ensure the Settings Provider is fully initialized
sleep 10

settings put global lid_behavior 1
settings put secure lid_behavior 1