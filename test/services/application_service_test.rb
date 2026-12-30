require "test_helper"

class ApplicationServiceTest < ActiveSupport::TestCase
  class Divide < ApplicationService
    def initialize(amount:, by:)
      @amount = amount
      @by = by
    end

    def call
      return failure("No se puede dividir por cero") if @by.zero?

      success(@amount / @by)
    end
  end

  class EmptyFailure < ApplicationService
    def call = failure([])
  end

  class Unimplemented < ApplicationService
  end

  test "devuelve un result exitoso con el valor" do
    result = Divide.call(amount: 10, by: 2)

    assert result.success?
    assert_not result.failure?
    assert_equal 5, result.value
    assert_empty result.errors
  end

  test "devuelve un result fallido con los errores" do
    result = Divide.call(amount: 10, by: 0)

    assert result.failure?
    assert_not result.success?
    assert_nil result.value
    assert_equal [ "No se puede dividir por cero" ], result.errors
  end

  test "failure exige al menos un error" do
    assert_raises(ArgumentError) { EmptyFailure.call }
  end

  test "exige que la subclase implemente call" do
    assert_raises(NotImplementedError) { Unimplemented.call }
  end
end
