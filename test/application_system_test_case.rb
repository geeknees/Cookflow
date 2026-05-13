# ABOUTME: Configures browser-style end-to-end tests for the Rails UI.
# ABOUTME: Uses RackTest so MVP flows can run quickly without a GUI browser.
require "test_helper"

class ApplicationSystemTestCase < ActionDispatch::SystemTestCase
  driven_by :rack_test
end
