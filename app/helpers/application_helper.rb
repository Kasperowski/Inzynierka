module ApplicationHelper
  def category_color_class(category)
    case category
    when 'wypieki' then 'bg-warning-subtle text-warning-emphasis border-warning'
    when 'hobby' then 'bg-info-subtle text-info-emphasis border-info' # Fioletowy/Niebieski dla Hobby
    when 'warzywa_owoce' then 'bg-success text-white'
    when 'nabial' then 'bg-info text-dark'
    when 'pieczywo' then 'bg-warning text-dark'
    when 'mieso' then 'bg-danger text-white'
    when 'napoje' then 'bg-primary text-white'
    when 'slodycze' then 'bg-danger-subtle text-danger-emphasis border-danger'
    when 'mrozonki' then 'bg-info-subtle text-info-emphasis'
    when 'elektronika' then 'bg-dark text-white'
    when 'chemia' then 'bg-secondary text-white'
    when 'apteka' then 'bg-success-subtle text-success-emphasis border-success'
    when 'dom_ogrod' then 'bg-secondary-subtle text-secondary-emphasis border-secondary'
    when 'zwierzeta' then 'bg-warning-subtle text-warning-emphasis'
    when 'ubrania' then 'bg-light text-dark border'
    else 'bg-light text-muted border'
    end
  end
end