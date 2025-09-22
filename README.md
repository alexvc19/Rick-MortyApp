# Rick and Morty App

APP iOS desarrollada con **SwiftUI**, siguiendo **MVVM** y **Clean Architecture**, que permite explorar personajes y capitulos de Rick and Morty, guardar favoritos y consultarlos offline.

## Características principales

- Arquitectura **MVVM** con separación clara de responsabilidades.
- **Clean Architecture** para facilitar mantenibilidad y testeo.
- Persistencia de datos usando **Core Data** para acceder a información offline.
- Acceso a favoritos protegido con **Face ID**.
- **Inyección de dependencias** utilizando **Swinject**.
- Consumo de la API de Rick and Morty para obtener personajes, episodios y localizaciones.

## Requisitos

- Xcode 15 o superior
- iOS 16 o superior
- Swift 5.9
- SPM (Swift Package Manager) para dependencias

## Instalación

1. Clona el repositorio:
   ```bash
   git clone https://github.com/alexvc19/Rick-MortyApp

2.- Abre el proyecto en Xcode:
cd rick-and-morty-app
open RickAndMortyApp.xcodeproj
