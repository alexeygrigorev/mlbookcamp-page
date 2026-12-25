---

title: Setting up a Kubernetes Cluster Locally
description: Kubernetes basics from Machine Learning Bookcamp and how to deploy a model to a local cluster with Minikube or MicroK8s
image: img/articles/cover/local-k8s.jpg
layout: article

---

This article covers:

*   The basics of Kubernetes: pods, nodes, deployments and services
*   Running a Kubernetes cluster locally
*   Deploying a deep learning model to this cluster

It’s based on chapter 9 of the book, where we serve the clothing classification model with TensorFlow Serving on Kubernetes. In the chapter we use EKS from AWS, but for learning Kubernetes, it’s beneficial to experiment with it locally.


## Introduction to Kubernetes

Kubernetes is a container orchestration platform. It sounds complex, but it’s nothing else but a place where we can deploy Docker containers. It takes care of exposing these containers as web services and scales these services up and down as the amount of requests we receive changes.

The main unit of abstraction in Kubernetes is a pod. A pod contains a single Docker image, and when we want to serve something, pods do the actual job. Pods live on a node &ndash; this is an actual machine.

To deploy an application, we define a deployment. We specify how many pods the application should have and which image should be used. When our application starts to get more requests, sometimes we want to add more pods to our deployment to handle the increase in traffic.

A service is the entry point to the pods in a deployment. The clients interact with the service, not individual pods. Clients outside of the Kubernetes cluster get to the services through ingress.

Suppose we have a service &ndash; Gateway. It has three pods: pod A and pod B on node 1, and pod D on node 2. When a client wants to send a request to the service, it’s first processed by the ingress, and then the service routes the request to one of the pods:

{% include figure.html src="/img/articles/k8s/cluster.svg" alt="A request goes from the client through the ingress to the Gateway service, and the service routes it to one of three pods on two nodes" %}


## Creating a cluster

To be able to deploy our services to a Kubernetes cluster, we need to have one. All the major cloud providers make it possible to set up a Kubernetes cluster in the cloud, but for learning you can also set it up locally using [Minikube](https://minikube.sigs.k8s.io/docs/start/) or [MicroK8s](https://microk8s.io/docs/getting-started). For managing resources in the cluster, we use [kubectl](https://kubernetes.io/docs/tasks/tools/install-kubectl/). The official documentation is sufficient for installing these tools.

Once it’s created, let’s get the list of currently running services. We haven’t deployed anything, so we expect to see only one service &ndash; Kubernetes itself:

```
$ kubectl get service
NAME         TYPE        CLUSTER-IP   EXTERNAL-IP   PORT(S)   AGE
kubernetes   ClusterIP   10.100.0.1   <none>        443/TCP   6m17s
```


## Deploying an application

In chapter 9 of the book, we have two services: Gateway and TF Serving. The users interact with Gateway, and it prepares the image and sends it to TF Serving:

{% include figure.html src="/img/articles/k8s/gateway-tf-serving.svg" alt="Gateway prepares the image and sends it to TF Serving. Each of them has a service in front of it" %}

For each of them, we need to configure a deployment and a service. This is the config for TF Serving:

```yaml
# tf-serving-clothing-model.yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: tf-serving-clothing-model
  labels:
    app: tf-serving-clothing-model
spec:
  replicas: 1
  selector:
    matchLabels:
      app: tf-serving-clothing-model
  template:
    metadata:
      labels:
        app: tf-serving-clothing-model
    spec:
      containers:
      - name: tf-serving-clothing-model
        # put your image here
        image: <YOUR_REGISTRY>:tf-serving-clothing-model
        ports:
          - containerPort: 8500
---
apiVersion: v1
kind: Service
metadata:
  name: tf-serving-clothing-model
  labels:
    app: tf-serving-clothing-model
spec:
  ports:
    - port: 8500
      targetPort: 8500
      protocol: TCP
      name: http
  selector:
    app: tf-serving-clothing-model
```

Apply it and check that the pod is running:

```
$ kubectl apply -f tf-serving-clothing-model.yaml
$ kubectl get pods
NAME                                         READY   STATUS    RESTARTS   AGE
tf-serving-clothing-model-56bc84678d-b6n4r   1/1     Running   0          108s
```

The service for Gateway is different. It needs to be publicly accessible, so services outside of our Kubernetes cluster can use it. For that, we need to use a special type of service &ndash; `LoadBalancer`.

You probably noticed that we needed to do quite a lot of things for deploying a single model. If you need to do it for tens or hundreds of models, it becomes problematic and repetitive. This is why we also cover Kubeflow in chapter 9 of [Machine Learning Bookcamp](http://bit.ly/mlbookcamp).


## Read next

* [Creating an EKS Cluster](/article/eks)
* [Creating a KFServing Cluster on EKS](/article/kfserving-eks-install)
* [Code for chapter 9](https://github.com/alexeygrigorev/mlbookcamp-code/tree/master/chapter-09-kubernetes)
