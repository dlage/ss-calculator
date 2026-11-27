namespace :apps01 do
  desc 'Check runtime, release layout and deployment permission'
  task :check do
    on roles(:app) do
      execute :sudo, '-n', '/usr/local/sbin/apps01-deploy', fetch(:apps01_service), 'check'
    end
  end

  desc 'Build the unpublished release and run migrations against its verified database'
  task :prepare do
    on roles(:app) do
      execute :setfacl, '-R', '-P', '-m', 'u:ss-calculator:rwX', release_path
      execute :find, release_path, '-type', 'd', '-exec', 'setfacl', '-m', 'd:u:dinis:rwx', '{}', '+'
      execute :setfacl, '-m', 'u:www-data:--x', release_path
      execute :setfacl, '-R', '-P', '-m', 'u:www-data:rX', release_path.join('public')
      execute :find, release_path.join('public'), '-type', 'd', '-exec', 'setfacl', '-m', 'd:u:www-data:rx', '{}', '+'
      execute :sudo, '-n', '/usr/local/sbin/apps01-deploy', fetch(:apps01_service), 'prepare', release_path
    end
  end

  desc 'Reload the active release and check HTTPS'
  task :restart do
    on roles(:app) do
      execute :sudo, '-n', '/usr/local/sbin/apps01-deploy', fetch(:apps01_service), 'restart'
    end
  end
end

after 'deploy:check', 'apps01:check'
before 'deploy:publishing', 'apps01:prepare'
after 'deploy:published', 'apps01:restart'
