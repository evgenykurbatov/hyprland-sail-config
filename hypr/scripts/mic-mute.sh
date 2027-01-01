#!/bin/sh
# Fn + F4: switch every microphone off or on together, not only the default one, so that
# "Microphone off" means nothing is listening. Muting the laptop's own microphones is also what
# lights the LED on the key. The default microphone decides the direction: if it is live, all are
# muted; if it is muted, all are unmuted. swayosd shows the result.
# Needs: wpctl, pw-dump (pipewire), jq, swayosd-client.

if wpctl get-volume @DEFAULT_AUDIO_SOURCE@ | grep -q MUTED; then
    mute=0 icon=microphone-sensitivity-high-symbolic  text="Microphone on"
else
    mute=1 icon=microphone-sensitivity-muted-symbolic text="Microphone off"
fi

wpctl set-mute @DEFAULT_AUDIO_SOURCE@ "$mute"
for id in $(pw-dump | jq -r '.[] | select(.info.props["media.class"] == "Audio/Source") | .id'); do
    wpctl set-mute "$id" "$mute"
done

swayosd-client --custom-icon "$icon" --custom-message "$text"
