function linux-setup() {
  case $(uname -s) in
  Linux)
  sudo apt-get update && sudo apt-get upgrade -y
  ## pip ag docker, etc
  sudo apt-get install python3-pip silversearcher-ag docker.io vim jq git vlc

  # Install VS Code
  echo "Installing VS Code..."
  sudo apt-get install -y wget apt-transport-https
  wget -q https://packages.microsoft.com/keys/microsoft.asc -O- | sudo apt-key add -
  sudo add-apt-repository "deb [arch=amd64] https://packages.microsoft.com/repos/vscode stable main"
  sudo apt-get update
  sudo apt-get install -y code

  # Install Signal Messenger
  echo "Installing Signal Messenger..."
  wget -O- https://updates.signal.org/desktop/apt/keys.asc | sudo apt-key add -
  echo "deb [arch=amd64] https://updates.signal.org/desktop/apt xenial main" | sudo tee -a /etc/apt/sources.list.d/signal-xenial.list
  sudo apt-get update
  sudo apt-get install -y signal-desktop

  # Install Insomnia
  echo "Installing Insomnia..."
  echo "deb [trusted=yes arch=amd64] https://download.konghq.com/insomnia-ubuntu/ default all" | sudo tee -a /etc/apt/sources.list.d/insomnia.list
  sudo apt-get update
  sudo apt-get install -y insomnia

  # Install Google Chrome
  echo "Installing Google Chrome..."
  wget https://dl.google.com/linux/direct/google-chrome-stable_current_amd64.deb -P /tmp
  sudo dpkg -i /tmp/google-chrome-stable_current_amd64.deb || sudo apt-get install --fix-broken -y
  rm /tmp/google-chrome-stable_current_amd64.deb

  ## homebrew
  read -p "Install homebrew? (y/n)" brew
  if  [[ $brew == "y" ]] || [[ $brew == "Y" ]]; then
    /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
    ## brew installs
    brew install \
        awscli \
        k9s \
        starship \
        virtualenvwrapper
  fi


  cat <<EOF >> ~/.zshrc
eval "$(/home/linuxbrew/.linuxbrew/bin/starship init zsh)"

# mkvirtualenv
export WORKON_HOME=/home/justin/.virtualenvs
export PROJECT_HOME=/home/justin/virtual
source /home/linuxbrew/.linuxbrew/bin/virtualenvwrapper.sh
export PATH="$HOME/.local/bin:$PATH"

# random
alias kb="kustomize build"
alias pipgrade='python -m pip install --upgrade pip'
export KUBECONFIG=~/.kube/openvpn-dev
export OVT_SRC=~/infra
export OVT_USR=${USER}

# homebrew
export HOMEBREW_CELLAR="/home/linuxbrew/.linuxbrew/Cellar"
export HOMEBREW_REPOSITORY="/home/linuxbrew/.linuxbrew/Homebrew"
export PATH="/home/linuxbrew/.linuxbrew/bin:/home/linuxbrew/.linuxbrew/sbin${PATH+:$PATH}"
export HOMEBREW_PREFIX="/home/linuxbrew/.linuxbrew"
export HOMEBREW_CELLAR="/home/linuxbrew/.linuxbrew/Cellar"

source ~/.virtualenvs/infra/bin/activate

# Additional configs from infra/bin/activate
source $OVT_SRC/ops-saas-shell-environment/k8s.sh
source $OVT_SRC/ops-saas-shell-environment/git.sh
alias tf="terraform"
alias aws-prod='export AWS_PROFILE=prod && aws sso login --profile prod'
alias aws-lab='export AWS_PROFILE=lab && aws sso login --profile lab'
alias aws-shared-dev='export AWS_PROFILE=shared-dev && aws sso login --profile shared-dev'
alias aws-uat='export AWS_PROFILE=uat && aws sso login --profile uat'
alias aws-shared-prod='export AWS_PROFILE=shared-prod && aws sso login --profile shared-prod'
alias aws-cs-sandbox='export AWS_PROFILE=cs-sandbox && aws sso login --profile cs-sandbox'

export PATH=$PATH:/usr/local/go/bin
export GOOGLE_AUTH_CREDENTIALS=~/.config/gcloud/application_default_credentials.json
export GOOGLEWORKSPACE_CREDENTIALS=~/.config/gcloud/application_default_credentials.json

export NEXT_PUBLIC_STRAPI_URL=https://strapi-development.openvpn.in
export NEXT_PUBLIC_WEBSITE_URL=https://openvpn.net
export NEXT_PUBLIC_WP_API_URL=https://wp-development.openvpn.in
export NEXT_PUBLIC_STRAPI_API_URL=https://strapi-development.openvpn.in
export PATH="/home/linuxbrew/.linuxbrew/opt/node@22/bin:$PATH"
EOF

  ;;
esac
}
