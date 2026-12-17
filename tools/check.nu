#!/usr/bin/env nu

const IGNORE = [
  scripts/chat # Requires emoji plugin for parsing to pass
]

# Check that dotfiles repo is in good shape
def main [] {
  assert-mise-dotfiles-exist
  assert-dotfiles-are-syntactically-correct
  assert-not-rekt
}

def assert-mise-dotfiles-exist [] {
  open mise.toml
  | get dotfiles
  | transpose target spec
  | get spec
  | each {
    if ($in |  describe) == 'string' {
      $in
    } else {
      $in.source
    }
  }
  | where $it !~ '^~'
  | where (glob $it | is-empty)
  | if ($in | is-not-empty) {
    print -e "Dotfile mappings that don't have a file in this repo:"
    $in | each {|f| print -e $"  ($f)" }
    exit 1
  }
}

def assert-dotfiles-are-syntactically-correct [] {
  tracked-files
  | with-filetype
  | assert-all-files-have-type
  # | assert-all-types-have-a-parser
  | assert-files-are-parseable
}

let PARSERS = {
  js: { is-js-parseable }
  json: { is-json-parseable }
  nu: { is-nu-parseable }
  toml: { is-toml-parseable }
  yaml: { is-yaml-parseable }
  yml: { is-yaml-parseable }
  gif: { true } # ignore binary file
  png: { true } # ignore binary file
}

def assert-all-files-have-type [] {
  let files = $in
  $files
  | where ($it.type? | is-empty)
  | get file
  | if ($in | is-not-empty) {
    print -e "Files that do not have a file type:"
    $in | each {|f| print -e $"  ($f)" }
    exit 1
  } else $files
}

def assert-all-types-have-a-parser [] {
  let files = $in
  let parsers = $PARSERS | transpose key value | get key
  $files
  | get type
  | uniq --count
  | where value not-in $parsers
  | if ($in | is-not-empty) {
    print -e "File types that do not have a parser:"
    print -e ($in | table)
    exit 1
  } else $files
}

def assert-files-are-parseable [] {
  where {|it|
    $PARSERS
    | get --optional $it.type
    | if ($in | is-empty) {
      false
    } else {
      let parser
      $it.file
      | do $parser
      | not $in
    }
  }
  | get file
  | if ($in | is-not-empty) {
    print -e "Files that do not parse:"
    $in | each {|f| print -e $"  ($f)" }
    exit 1
  }
}

def assert-not-rekt [] {
  if (git --list-cmds=alias) !~ rekt {
    print "No git rekt"
  } else if (^git rekt | complete | $in.exit_code != 0) {
    print -e "rekt"
    exit 1
  }
}

def tracked-files [] {
  ^git ls-files '*'
  | lines
  | where $it not-in $IGNORE
}

def with-filetype [] {
  each {|file|
    $file
    | path parse
    | if ($in.extension | is-not-empty) {
      get extension
    } else if $in.stem == '.editorconfig' {
      'ini'
    } else if $in.stem starts-with '.' {
      $in.stem | str replace '.' ''
    } else {
      open --raw $file
      | lines
      | first
      | match $in {
        $x if ('nu' in $x) => 'nu'
        $x if ('nvim' in $x) => 'lua'
        $x if ('bash' in $x) => 'bash'
        $x if ('sh' in $x) => 'sh'
        $x if ('bb' in $x) => 'clj'
      }
    }
    | {
      file: $file
      type: $in
    }
  }
}

def is-toml-parseable [] {
  try {
    open --raw $in
    | from toml
    true
  } catch {
    false
  }
}

def is-json-parseable [] {
  try {
    open --raw $in
    | from json
    true
  } catch {
    false
  }
}

def is-yaml-parseable [] {
  try {
    open --raw $in
    | from yaml
    true
  } catch {
    false
  }
}

def is-js-parseable [] {
  open --raw $in
  | ^node --input-type=module --check
  | complete
  | get exit_code
  | $in == 0
}

def is-nu-parseable [] {
  nu-check $in
}
