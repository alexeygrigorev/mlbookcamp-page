# Illustrations

Every illustration on the site is one of these:

- Diagram: an SVG rendered from a JSON file in this folder with
  [diagram-creator](https://github.com/alexeygrigorev/diagram-creator), default style, canvas 740 px wide.
  Edit the JSON and run `./diagrams/render.sh`. Don't edit the SVG by hand.
- Screenshot: a real capture of a UI (AWS, Jupyter). Don't redraw it.
- Cover: 940x550, generated from the template in `previews/`.

Add diagrams and screenshots with the include, always with alt text:

    {% include figure.html src="/img/articles/k8s/cluster.svg" alt="..." %}
    {% include figure.html type="screenshot" src="/img/articles/aws/iam.png" alt="..." %}

Colors: blue is the reader's side (client, user, terminal), purple is what passes requests on
or gives access (service, ingress, load balancer, console), amber is what runs (pod, model, instance),
green is storage and configuration, gray is inactive.
