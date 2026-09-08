# Safety Transfers

Landing page de transporte executivo. Página única, HTML/CSS/JS puro — sem build, sem dependências de pacote.

## Rodar localmente

```
powershell -ExecutionPolicy Bypass -File serve.ps1
```

Abre em http://localhost:8480. Precisa de servidor HTTP (não abra o `index.html` direto pelo `file://`): os GLBs e o scrub de vídeo dependem de requisições com Range.

Qualquer servidor estático serve. Com Python:

```
python -m http.server 8480
```

## Estrutura

| | |
|---|---|
| `index.html` | o site inteiro — markup, estilos e scripts |
| `model-viewer.min.js` | `<model-viewer>` auto-hospedado (relógio e escudo 3D) |
| `watch.glb`, `shield.glb`, `dot.glb` | modelos 3D |
| `frames.jpg` | folha de sprites 12×10 — vídeo do drone raspado por scroll em "Nossos Serviços" |
| `door.jpg` | folha de sprites 10×6 — porta do carro abrindo, em "Porque ir de Safety" |
| `bmw.mp4` | vídeo de fundo da capa |
| `kia/volvo/van/azera.mp4` | vídeos da frota, carregados sob demanda |
| `frota/` | fotos da frota e das soluções |
| `logos/` | logos dos clientes (carrossel) |
| `env.hdr`, `interior360.jpg` | ambiente HDR e panorama do interior |

## Pendências

- `EMAIL_CONTATO` em `index.html` está vazio — o formulário de contato não envia até receber o e-mail de destino.

## Peso

~84 MB, quase tudo em vídeo. Se o repositório ficar pesado demais, os `.mp4` são os candidatos naturais a Git LFS ou a um CDN externo.
