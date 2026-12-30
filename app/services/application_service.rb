# Base de los services: se invocan con .call y siempre devuelven un Result.
# Las subclases implementan #call y terminan con success(...) o failure(...).
class ApplicationService
  Result = Data.define(:value, :errors) do
    def success? = errors.empty?
    def failure? = !success?
  end

  def self.call(...) = new(...).call

  private_class_method :new

  def call
    raise NotImplementedError, "#{self.class} debe implementar #call"
  end

  private

  def success(value = nil)
    Result.new(value: value, errors: [])
  end

  # Acepta uno o más mensajes, o un arreglo como record.errors.full_messages.
  def failure(*errors)
    errors = errors.flatten.compact_blank
    raise ArgumentError, "failure requiere al menos un error" if errors.empty?

    Result.new(value: nil, errors: errors)
  end
end
