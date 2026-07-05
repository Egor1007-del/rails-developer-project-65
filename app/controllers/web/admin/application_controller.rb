module Web
  module Admin
    class ApplicationController < Web::ApplicationController
      layout "web/admin/application"

      before_action :require_admin!
    end
  end
end
