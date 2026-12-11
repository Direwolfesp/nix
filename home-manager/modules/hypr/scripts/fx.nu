def main [
  url: string, # Twitter video post to download
  --output (-o): path, # Save the downloaded video here
] {
  let out = $output | default ("~/Videos/memes/" ++ (random chars -l 15) ++ ".mp4")

  let url = $url
    | url parse
    | reject query fragment params
    | update host { |url|
        if $url.host == "x.com" {
          "fixup" ++ $url.host
        } else {
          $url.host
        }
    }
    | update path { |url|
      if not ($url.path | str ends-with ".mp4") {
        $url.path ++ ".mp4" 
      } else {
        $url.path
      }
    }
    | url join

  http get $url | save --progress $out
  print $"Video downloaded to ($out)"
}
