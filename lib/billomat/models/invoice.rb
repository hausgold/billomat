# frozen_string_literal: true

module Billomat
  module Models
    # Representation of the invoice resource
    class Invoice < Base
      # @return [String] the resource's base path
      def self.base_path
        '/invoices'
      end

      # @return [String] the resource's name
      def self.resource_name
        'invoice'
      end

      # Completes the invoice by calling the Complete action.
      def complete!
        Billomat::Actions::Complete.new(id).call
      end

      # Cancels the invoice by calling the Cancel action.
      def cancel!
        Billomat::Actions::Cancel.new(id).call
      end

      # Sends the invoice as an email to the given recipient.
      #
      # @param [String] recipient The email address of the recipient
      def send_email(recipient)
        email_params = { recipients: { to: recipient } }

        Billomat::Actions::Email.new(id, email_params).call
      end

      # Allows to download the invoice as an PDF.
      def to_pdf
        Billomat::Actions::Pdf.new(id).call
      end

      # Validates whether Billomat can build an e-invoice from the invoice.
      #
      # @raise [Billomat::EInvoiceValidationError] with the findings
      def validate_e_invoice
        Billomat::Actions::ValidateEInvoice.new(id).call
      end

      # Generates the ZUGFeRD PDF of the completed invoice.
      #
      # @return [Hash] the document details incl. a temporary download +url+
      def zugferd
        Billomat::Actions::EInvoice.new(id, :zugferd).call
      end

      # Generates the e-invoice XML (CII) of the completed invoice.
      #
      # @return [Hash] the document details incl. a temporary download +url+
      def e_invoice_xml
        Billomat::Actions::EInvoice.new(id, :xml).call
      end
    end
  end
end
