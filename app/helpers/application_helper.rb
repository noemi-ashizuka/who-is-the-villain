module ApplicationHelper
  def verdict_badge_class(deed)
    score = deed.villain_score.to_i
    case score
    when -1     then "flagged"
    when 0..10  then "sainted-hero"
    when 11..35 then "mostly-innocent"
    when 36..55 then "morally-grey"
    when 56..75 then "kinda-shady"
    else             "pure-menace"
    end
  end
end
