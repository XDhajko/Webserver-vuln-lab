Vagrant.configure("2") do |config|
  # Common box and settings
  config.vm.box = "ubuntu/jammy64"
  config.vm.boot_timeout = 600 # Increase timeout to 10 minutes

  # Global VirtualBox configuration
  config.vm.provider "virtualbox" do |vb|
    vb.memory = "2048"    # Increase RAM
    vb.cpus = 2           # Increase CPU
    vb.gui = false
  end
  
  # Provisioning with Ansible (Currently disabled to allow manual run from WSL)
  # config.vm.provision "ansible" do |ansible|
  #   ansible.playbook = "ansible/site.yml"
  #   ansible.become = true
  #   ansible.tags = ENV['VAGRANT_ANSIBLE_TAGS'] || "baseline"
  # end

  # --- Apache VM ---
  config.vm.define "apache" do |apache|
    apache.vm.hostname = "vm-apache"
    apache.vm.network "private_network", ip: "192.168.56.10"
  end

  # --- Nginx VM ---
  config.vm.define "nginx" do |nginx|
    nginx.vm.hostname = "vm-nginx"
    nginx.vm.network "private_network", ip: "192.168.56.11"
  end

  # --- OpenLiteSpeed VM ---
  config.vm.define "ols" do |ols|
    ols.vm.hostname = "vm-ols"
    ols.vm.network "private_network", ip: "192.168.56.12"
  end
end
