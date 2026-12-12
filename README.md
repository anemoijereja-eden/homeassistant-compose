## Self-hosted local AI and home automation ecosystem

### - Overview -
This project deploys a complete stack for a local home automation system based around Homeassistant, with advanced AI features that create a powerful, private alternative to leading commercial platforms, and achieves parity with, or outperforms, commercial options.
The core AI stack is built around Ollama to provide local LLMs and process voice and text commands, as well as performing advanced actions with them. as an example, it's possible to ask it to turn on all the lights in a room, and set them to the color of a glacier.the entire voice pipeline is run on your own machine, and no data is ever sent to the cloud.
The stack also provides Open Webui, which provides a production grade interface for interacting with the LLMs hosted, and can be connected back to homeassistant through it's MCP server, which allows outside AI tools to hook into it.

### Architectural Diagram
```mermaid
architecture-beta
    group compose(server)[Compose]
    service homeassistant(server)[Homeassistant] in compose
    service ollama(server)[Ollama] in compose
    service whisper(server)[Whisper] in compose
    service retrotalk(server)[Retrotalk] in compose
    service openwakeword(server)[Openwakeword] in compose
    service openwebui(cloud)[Open Webui] in compose

    retrotalk:R -- L:homeassistant
    whisper:L -- R:homeassistant
    homeassistant:T -- B:openwakeword
    ollama:T -- B:homeassistant
    ollama:R -- L:openwebui
```
The lines represent which services connect with each other.

### Key Features
- Local LLMs provide intelligence 
- Privacy-first voice interaction
- Automated deployment and updating
- Fully-integrated home automation

### Deployment
This project depends on Docker and Git, and is only tested for deployment on a linux server.

Installation Steps:

1. Clone the repository and enter the directory
```bash
git clone https://github.com/anemoijereja-eden/homeassistant-compose && cd homeassistant-compose
```

2. Configure the environment
These commands make a copy of the .env file and automatically populates the prod secret with a generated value
Note: this is somewhat fragile and will only reliably work on linux systems, if you're using MacOS or BSD, you should generate the secret and insert it manually.
```bash
cp .env.example .env
sed -i "s/your-generate-secret-key-here/$(openssl rand -hex 32)/g" .env
```


3. Run the updater script
This script will automatically build the containers and bring them up
```bash
./update.sh
```

### Setup
For detailed guides on configuration, refer to the Homeassistant and Open Webui documentation:
- https://www.home-assistant.io/docs/
- https://docs.openwebui.com/

Homeassistant can be accessed at host_ip:8123
open-webui can be found at host_ip:3000
For initial setup, you'll need to add all of the services into homeassistant as integrations in the settings menu.

# Engineering Notes:
- Tooling
  - The update.sh script was designed to be a resiliant way to manage these containers. it automates all the stack-specific behavior, and used a strict execution order designed to ensure it stops execution if anything isn't set up properly using bash's -e flag and strict dependency checks.
  - The compose itself was designed to bundle everything together as cleanly as possible

- Architectural Trade-offs
  - Security vs functionality: Homeassistant requires full access to the host network for auto-discovery features. for my setup, I deemed this tradeoff to be worth the potential security implications. This decision also makes it more difficult to manage container networking, which may result in it being altered down the line/
  - Local Build Context: Retrotalk, while being preferred to the standard text-to-speech engine, isn't available in a hosted container and needs to be built from local context. the update script tooling was designed to smooth this over.
  - Hardware Assumptions: This compose was designed assuming an Nvidia graphics card would be available for LLM inferencing. if you want to use it with an intel or amd card, the compose would need to be edited to reflect that



