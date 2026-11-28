server ENV.fetch('APPS01_HOST', 'usaserver4.senolage.net'),
       user: 'dinis', roles: %w[app db web], primary: true
set :apps01_service, 'ss-calculator'
set :branch, ENV.fetch('DEPLOY_REF', 'codex/apps01-rvm-deploy')
set :deploy_to, '/srv/www/ss-calculator-live'
set :rails_env, 'production'
set :default_env, {}
set :linked_files, %w[.env config/master.key config/credentials.yml.enc]
set :linked_dirs, %w[log storage public/system public/uploads]
set :ssh_options, { forward_agent: true, auth_methods: %w[publickey], verify_host_key: :always }
set :git_environmental_variables, { git_ssh_command: 'ssh -o StrictHostKeyChecking=yes' }
