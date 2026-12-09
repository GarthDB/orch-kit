for f in job-*.json; do r=${f#job-}; r=${r%.json}
 ev=$(gh run view $r -R adobe/spectrum-design-data --json event -q .event)
 echo "== $r $ev"
 jq -r '"queue_s=\((.started_at|fromdate)-(.created_at|fromdate)) total_s=\((.completed_at|fromdate)-(.started_at|fromdate))", (.steps[]|select(.completed_at!=null and .started_at!=null)|"  \(.name): \((.completed_at|fromdate)-(.started_at|fromdate))s")' $f
 grep -aE '▮▮▮▮ [a-z0-9-]+:[a-zA-Z0-9-]+ \([0-9]' clean-$r.txt | sed -E 's/.*▮▮▮▮ //; s/, [0-9a-f]+\)/)/' | tr '\n' ';'; echo
 grep -aE 'Summary \[|Starting [0-9]+ tests|Cache restored|cache hit|Cache not found|No cache found' clean-$r.txt | sed 's/.*Z //' | cut -c1-160
 grep -aE '^.{0,80}Time: ' clean-$r.txt | sed 's/.*Z //'
done
