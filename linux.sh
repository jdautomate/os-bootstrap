function linux-setup() {
  case $(uname -s) in
  Linux)
  sudo apt-get update && sudo apt-get upgrade -y
  ## pip ag docker, etc
  sudo apt-get install python3-pip silversearcher-ag docker.io vim jq git

  ## homebrew
  read -p "Install homebrew? (y/n)" brew
  if  [[ $brew == "y" ]] || [[ $brew == "Y" ]]; then
    /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
    ## brew installs
    brew install \
        argocd \
        awscli \
        k9s \
        saml2aws \
        starship \
        virtualenvwrapper
  fi


  ## direnv
  curl -sfL https://direnv.net/install.sh | bash

  ## oh-my-zsh
  read -p "Install oh-my-zsh? (y/n)" ohmy
  if grep -q "[yY]" <<< $ohmy; then
      sh -c "$(curl -fsSL https://raw.github.com/ohmyzsh/ohmyzsh/master/tools/install.sh)"
  fi

  ## some zshrc additions
  cat <<EOF >> ~/.zshrc
  # starship
  eval "$(starship init zsh)"
  # direnv
  eval "$(direnv hook zsh)"

  # mkvirtualenv
  export WORKON_HOME=$HOME/.virtualenvs
  export PROJECT_HOME=$HOME/virtual
  source ~/.local/bin/virtualenvwrapper.sh

  # random
  alias kb="kustomize build"
  alias pipgrade='python -m pip install --upgrade pip'
  export KUBECONFIG=~/.kube/openvpn-dev
  export OVT_SRC=~/infra
  export OVT_USR=${USER}

  # homebrew
  echo '# Set PATH, MANPATH, etc., for Homebrew.' >> $HOME/.zprofile
  echo 'eval "$(/home/linuxbrew/.linuxbrew/bin/brew shellenv)"' >> $HOME/.zprofile
  eval "$(/home/linuxbrew/.linuxbrew/bin/brew shellenv)"
  EOF

  mkvirtualenv openvpn
  source ~/.virtualenvs/openvpn/bin/activate
  pip install ansible
  cat <<EOF >> ~/.ansible.cfg
  [defaults]
  forks = 25
  retry_files_enabled = True
  retry_files_save_path = /tmp/
  stdout_callback = community.general.yaml
  [inventory]
  cache=True
  cache_plugin=memory
  enable_plugins = auto,yaml,host_list,ini
EOF

  ln -s $OVT_SRC/ops-saas-ansible/ ~/.ansible/collections/ansible_collections/openvpn
  ;;
esac
}
