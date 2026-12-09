# frozen_string_literal: true

module Billomat
  module Actions
    # Validates whether Billomat can build a valid e-invoice from an invoice.
    # Drafts can be validated, too.
    #
    # @example
    #   Billomat::Actions::ValidateEInvoice.new('1235').call
    class ValidateEInvoice
      # @param invoice_id [String] the invoice ID
      # @return [Billomat::Actions::ValidateEInvoice]
      def initialize(invoice_id)
        @invoice_id = invoice_id
      end

      # Calls the gateway.
      #
      # @return [TrueClass]
      # @raise [Billomat::EInvoiceValidationError] when the invoice data
      #   violates e-invoice business rules
      def call
        Billomat::Gateway.new(:get, path).run

        true
      rescue Billomat::GatewayError => e
        raise unless e.original_exception.http_code == 422

        raise Billomat::EInvoiceValidationError, e.original_exception
      end

      # @return [String] the path for the validate action
      def path
        "/e-invoice/#{@invoice_id}/validate"
      end
    end
  end
end
