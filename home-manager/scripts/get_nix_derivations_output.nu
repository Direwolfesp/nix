def main [derivation: path] {
  nix --extra-experimental-features nix-command derivation show $derivation 
  | from json 
  | get derivations 
  | transpose derivation info
  | each {|e|
    $e.info.outputs
    | transpose output info
    | each {|o|
        $"($e.derivation) [($o.output)] -> ($o.info.path)"
    }
  } 
  | to text
}
