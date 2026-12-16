use std/log

def "notify err" [...msg: string] {
  log error ($msg | str join ' ')
  notify-send --urgency=critical --expire-time 5000 ...$msg
}

def "notify info" [...msg: string] {
  log info ($msg | str join ' ')
  notify-send ...$msg
}

const FORMAT_SPEC = (
  "bv*[height<=1080][vcodec^=avc1][ext=mp4]+ba[acodec^=mp4a][ext=m4a]/" ++
  "bv*[height<=1080][vcodec^=avc1]+ba[acodec^=mp4a]/" ++
  "bv*[height<=1080][ext=mp4]+ba[ext=m4a]/" ++
  "bv*[height<=1080]+ba/" ++
  "b[height<=1080]/bv*+ba/b"
)

const TEMP_DEFAULT = "/tmp/dl-clip"
const PERM_DEFAULT = "Videos"

def mode_str [dest: string]: nothing -> string {
  if $dest starts-with $TEMP_DEFAULT {
    "temp"
  } else {
    "perm"
  }
}

def "ytdl download" [ url: string, dest: path ] {
  notify info $"Starting download [(mode_str $dest)]" $"url: ($url)"
  (yt-dlp --no-playlist  --restrict-filenames
    --format $FORMAT_SPEC --merge-output-format mp4
    --remux-video mp4 --output ($dest | path join "./%(title).80B [%(id)s].%(ext)s")
    --no-warnings --no-simulate
    --newline --print "after_move:DOWNLOAD_COMPLETE|%(filepath)s"
    $url) | complete
}


def main [
  --temp (-t), # Saves video to temporal directory (default: /tmp/dl-clip/)
  --perm (-p) # Saves video to permanent directory (default: ~/Videos/)
  url?: string # URL of the video, defaults to clipboard
] {
  let url = $url | default {
    try { wl-paste --no-newline --type text/plain | url parse | url join }
  }

  if $url == null {
    notify err "Provided URL is not valid"
    return
  } 

  let out_dir = if $perm {
    $env.HOME | path join $PERM_DEFAULT
  } else {
    $TEMP_DEFAULT
  }

  let res = ytdl download $url $out_dir

  if $res.exit_code != 0 {
    notify err "Failed to download video." $"yt-dlp: ($res.stderr)" 
    return
  } 

  let final_path = ($res.stdout | str replace "DOWNLOAD_COMPLETE|" "")
  $"file://($final_path)" | wl-copy --type "text/uri-list"
  notify info "Video copied to clipboard" $"video saved to '($final_path | str trim)'"
}
