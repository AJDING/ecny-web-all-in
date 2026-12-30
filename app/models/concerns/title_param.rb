# URLs carry the record's proper name: /intro-all-in-first-steps, /videos/welcome-to-all-in.
# Old slug URLs keep working because find_by_param! accepts either.
module TitleParam
  extend ActiveSupport::Concern

  def to_param = title.to_s.parameterize.presence || slug

  class_methods do
    def find_by_param!(param)
      param = param.to_s
      find_by(slug: param) || all.detect { |r| r.to_param == param } ||
        raise(ActiveRecord::RecordNotFound, "Couldn't find #{name} '#{param}'")
    end

    def find_by_param(param)
      find_by_param!(param)
    rescue ActiveRecord::RecordNotFound
      nil
    end
  end
end
