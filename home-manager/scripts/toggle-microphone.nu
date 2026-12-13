
pactl set-source-mute 0 toggle

let muted = pactl -f json get-source-mute | from json | get mute
  
if $muted {
  notify-send "Muted microphone"
} else {
  notify-send "Unmuted microphone"
}
