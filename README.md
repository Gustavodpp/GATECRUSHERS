# Trampa de Fuego
Como ya tenia colisiones dentro de mi juego decidi añadir una adicional.
Se trata de una trampa de fuego que aparece en el suelo 
cuando muere un enemigo de tierra y hace daño al jugador si la toca

# Cómo funciona?
-Al morir un enemigo, hay un 100 % de probabilidad (lo modificaré luego) de que se cree una escena de fuego en su posición.
-Usa un AnimatedSprite2D con la animación de la llama.
-Es un Area2D con su forma y máscara configuradas para detectar al jugador y llamar a su función de recibir daño.
-Desaparece luego de 3 segundos con un temporizador.