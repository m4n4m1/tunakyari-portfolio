class Event < ApplicationRecord
scope :within_one_week, -> { where(time: Time.current..1.week.from_now).order(time: :asc) }
end

