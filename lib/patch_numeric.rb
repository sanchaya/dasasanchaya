# Prevent recursive Numeric#to_i to avoid stack overflow
class Numeric
  def to_i(fallback = 0)
    fallback.to_i
  end
end
