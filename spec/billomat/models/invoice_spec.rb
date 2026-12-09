# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Billomat::Models::Invoice do
  let(:invoice) { described_class.new(id: '1234') }
  let(:url) { 'https://example.billomat.net/api/e-invoice/1234' }

  def stub_api(url, code: 200, body: 'null')
    response = instance_double(RestClient::Response, code: code, body: body)
    expectation = receive(:execute).with(hash_including(method: :get, url: url))

    if code < 300
      allow(RestClient::Request).to expectation.and_return(response)
    else
      error = RestClient::ExceptionWithResponse.new(response, code)
      allow(RestClient::Request).to expectation.and_raise(error)
    end
  end

  it 'has a base path' do
    expect(described_class.base_path).to be_a(String)
  end

  it 'has a resource name' do
    expect(described_class.resource_name).to be_a(String)
  end

  describe '#validate_e_invoice' do
    let(:findings) do
      ['Field "buyer_reference" is required', 'Field "unit" is invalid']
    end
    let(:error) do
      invoice.validate_e_invoice
    rescue Billomat::GatewayError => e
      e
    end

    it 'returns true for a valid invoice' do
      stub_api("#{url}/validate", body: '{"e-invoice":""}')
      expect(invoice.validate_e_invoice).to be(true)
    end

    context 'with multiple findings' do
      before do
        body = { errors: { error: findings } }.to_json
        stub_api("#{url}/validate", code: 422, body: body)
      end

      it 'raises a validation error' do
        expect(error).to be_a(Billomat::EInvoiceValidationError)
      end

      it 'exposes the findings' do
        expect(error.findings).to eql(findings)
      end

      it 'lists the findings in the message' do
        expect(error.message).to include(findings.join(', '))
      end
    end

    context 'with a single finding' do
      before do
        body = { errors: { error: findings.first } }.to_json
        stub_api("#{url}/validate", code: 422, body: body)
      end

      it 'wraps the finding' do
        expect(error.findings).to eql([findings.first])
      end
    end

    context 'with another failure' do
      before do
        body = { errors: { error: 'feature not allowed' } }.to_json
        stub_api("#{url}/validate", code: 403, body: body)
      end

      it 'raises a generic gateway error' do
        expect(error).to be_instance_of(Billomat::GatewayError)
      end
    end
  end

  { zugferd: 'zugferd', e_invoice_xml: 'xml' }.each do |method, format|
    describe "##{method}" do
      let(:document) { { 'type' => format, 'url' => 'https://s3/doc' } }

      it 'returns the document details' do
        stub_api("#{url}/#{format}", body: { 'e-invoice' => document }.to_json)
        expect(invoice.public_send(method)).to eql(document)
      end
    end
  end
end
