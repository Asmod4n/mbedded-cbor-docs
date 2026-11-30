include "snippet";
def hex_bytes: split(" ") | map(select(. != ""));
def literal_lines($hex): [ $hex | hex_bytes | . as $b | range(0; length; 16) as $i | "    \"" + ($b[$i:($i + 16)] | map("\\x" + .) | join("")) + "\"" ];
def uses($calls; $word): ($calls | map(.call) | join("\n")) | test("\\b" + $word + "\\b");
def without_strings: gsub("\"(?:[^\"\\\\]|\\\\.)*\""; "\"\"");
def key_of: .ns + "::" + .name;
def closed($all; $keys): ([ $keys[] as $k | $all[] | select(key_of == $k) | .uses[] ] + $keys | unique) as $n
  | if ($n | length) == ($keys | length) then $keys else closed($all; $n) end;
def type_lines($spec; $group):
  ([ $groups[0].groups[] | select(.name == $group) | .types // empty ] | first) as $ns
  | if $ns == null then [] else
      ($spec.calls | map(.call) | join("\n") | without_strings) as $text
      | $types[0] as $all
      | closed($all; [ $all[] | select(.ns == $ns) | select(.name as $n | $text | test("\\b" + $n + "\\b")) | key_of ]) as $keys
      | [ $all[] | select(key_of as $k | $keys | index($k)) ] as $used
      | [ $used[] | .struct ] + [ $used[] | .description[] ]
    end;
def string_literals_using($text): if ($text | without_strings | test("\"\"s\\b")) and ($text | contains("std::string_literals") | not)
  then ["using namespace std::string_literals;"] else [] end;
def group_snippet($group): snippet($group) as $text
  | if $text == "" then "" else type_lines({calls: [{call: $text}]}; $group) + string_literals_using($text) + [$text] | join("\n") end;
def literal_using($spec): if ($spec.calls | any(.call | test("_edn\\b"))) then ["using namespace cbor::literals;"] else [] end;
def byte_count($hex): ($hex | hex_bytes | length) as $n | ($n | tostring) + (if $n == 1 then " byte: " else " bytes: " end) + $hex;
def raw_delimiter($text): if ($text | contains(")\"")) then "cbor" else "" end;
def bytes_lines($spec; $item):
  if $spec.message != null then
    raw_delimiter($spec.message) as $d
    | ["std::string bytes = *cbor::diag2cbor(R\"" + $d + "(" + $spec.message + ")" + $d + "\");  // " + byte_count($item.hex)]
  else
    literal_lines($item.hex) as $lits
    | (if ($item.notation // "") == "" then "" else "  // " + $item.notation end) as $comment
    | ["using namespace std::string_literals;", "std::string bytes =" + $comment]
    + ($lits | to_entries | map(.value + (if .key == (($lits | length) - 1) then "s;" else "" end)))
  end;
def data_lines($spec; $item; $group):
  type_lines($spec; $group) + literal_using($spec) + bytes_lines($spec; $item)
  + (if uses($spec.calls; "doc")
     then ["auto const doc = cbor::lazy::adopt(" + (if uses($spec.calls; "bytes") then "std::string{bytes}" else "std::move(bytes)" end) + ");"]
     else [] end);
def play_lines($spec; $item; $group): data_lines($spec; $item; $group) + [ $spec.calls[] | .call + ";\t" + .result ];
def example_item($examples; $bytes; $qname): ([ range(0; $examples | length) | select($examples[.].page == $qname and $examples[.].shown) ] | .[0]) as $i
  | if $i == null then null else $bytes[$i] end;
def plain_code($spec; $item; $w; $group):
  data_lines($spec; $item; $group)
  + [ $spec.calls[] | (.call + ";") as $statement | ($statement + "  // " + .result) as $one
      | if ($one | length) <= $w then $one else ($statement, ("    // " + .result)) end ];
