
class Profile < ApplicationRecord
  belongs_to :user

  has_one_attached :avatar

  validate :avatar_must_be_an_image
  validate :avatar_size_must_be_valid

  private

  def avatar_must_be_an_image
    return unless avatar.attached?

    allowed_types = %w[image/jpeg image/png image/webp]

    unless allowed_types.include?(avatar.content_type)
      errors.add(:avatar, "must be a JPEG, PNG, or WebP image")
    end
  end

  def avatar_size_must_be_valid
    return unless avatar.attached?

    if avatar.byte_size > 5.megabytes
      errors.add(:avatar, "must be smaller than 5 MB")
    end
  end
end
