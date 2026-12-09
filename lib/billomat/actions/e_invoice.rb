# frozen_string_literal: true

module Billomat
  module Actions
    # Fetches the e-invoice of a completed invoice, either as hybrid
    # ZUGFeRD PDF (+:zugferd+) or as plain CII XML (+:xml+). Billomat
    # generates and stores the document on the first call, so a later invoice
    # email carries the e-invoice instead of the plain PDF.
    #
    # @example
    #   Billomat::Actions::EInvoice.new('1235', :zugferd).call
    #   # => { 'element_id' => '1235', 'type' => 'zugferd',
    #   #      'filename' => 'invoice_1235.pdf', 'url' => 'https://...' }
    class EInvoice
      # @param invoice_id [String] the invoice ID
      # @param format [Symbol] the e-invoice format (+:zugferd+ or +:xml+)
      # @return [Billomat::Actions::EInvoice]
      def initialize(invoice_id, format)
        @invoice_id = invoice_id
        @format = format
      end

      # Calls the gateway.
      #
      # @return [Hash] the document details, the download +url+ is valid
      #   for 20 minutes
      def call
        Billomat::Gateway.new(:get, path).run['e-invoice']
      end

      # @return [String] the path for the e-invoice action
      def path
        "/e-invoice/#{@invoice_id}/#{@format}"
      end
    end
  end
end
