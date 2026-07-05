Rails.application.config.middleware.use OmniAuth::Builder do
  provider :github, ENV.fetch("GITHUB_CLIENT_ID", ""), ENV.fetch("GITHUB_CLIENT_SECRET", ""), scope: "user"
end

if Rails.env.test?
  OmniAuth.config.test_mode = true

  OmniAuth.config.mock_auth[:github] = OmniAuth::AuthHash.new(
    provider: "github",
    uid: "",
    info: { email: "", name: "" },
    extra: { admin: false }
  )

  OmniAuth.config.before_callback_phase do |env|
    params = env["omniauth.params"] || {}
    mock_auth = OmniAuth.config.mock_auth[:github]

    email = params["email"].presence || mock_auth.info.email.presence || "user@test.com"
    name = params["name"].presence || mock_auth.info.name.presence || User.find_by(email: email)&.name
    nickname = params["nickname"].presence || mock_auth.info.nickname.presence

    env["omniauth.auth"] = OmniAuth::AuthHash.new(
      provider: "github",
      uid: email,
      info: {
        email: email,
        name: name,
        nickname: nickname
      },
      extra: {
        admin: params["admin"] == "true"
      }
    )
  end
end
