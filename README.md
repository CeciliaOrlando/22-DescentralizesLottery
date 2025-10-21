🎰 DecentralizedLottery.sol: ¡Mi Lotería Criptográfica!
¡Hey! Soy yo, el/la creador/a de esta maravilla descentralizada. ¿Recuerdas cuando me preguntaba cómo diablos generar un número verdaderamente aleatorio en la blockchain? ¡Pues lo resolví! Este contrato es la prueba de que se puede crear una lotería justa, transparente y sin trampas gracias a la magia de Chainlink.

🧠 Conceptos Maestros: Mi Brújula de Aprendizaje
Este proyecto fue un nivel Boss para mí. Aquí está el resumen de lo que tuve que dominar (y tú también puedes hacerlo):

1. El Dilema de la Aleatoriedad (RNG)
El Problema: La blockchain es como una calculadora gigante: ¡totalmente determinista! Intentar usar datos en cadena (como el hash de bloque o el timestamp) es una invitación a que los mineros hagan trampa. ¡Adiós, justicia!

La Solución: Chainlink VRF (Verifiable Random Function). Esta fue mi llave maestra. VRF genera el número fuera de la cadena y luego lo envía al contrato con una prueba criptográfica de que es 100% aleatorio y no ha sido manipulado. ¡Es como tener un notario público de la aleatoriedad!

2. Cadena de Suministro de la Suerte (Chainlink VRF V2)
Integrar VRF fue el corazón del proyecto. Aprendí el flujo crucial:

Suscripción: Necesitas una cuenta de suscripción fondeada con tokens LINK para pagar por las solicitudes de aleatoriedad.

endLottery(): Esta función llama al Coordinador VRF de Chainlink y solicita un número aleatorio, gastando un poco de LINK.

fulfillRandomWords(): ¡La función mágica! Es un callback (una llamada de vuelta) que solo el nodo de Chainlink puede ejecutar. Recibe el número aleatorio y es donde se ejecuta la lógica del sorteo.

3. La Lógica del Sorteo y el Flujo de Fondos
El código tiene una vida interna clara:

Estados (Enum): Usé un enum (LotteryState) para asegurarme de que nadie pueda entrar mientras estoy calculando el ganador, ni puedo calcular si la lotería ya está abierta. Esto es clave para la seguridad.

OPEN ➡️ CALCULATING_WINNER ➡️ OPEN

Gestión de Fondos: Cuando un jugador gana, el contrato no solo le da un porcentaje; ¡le envía absolutamente todo el Ether que tenga el contrato! (Menos los costos de Chainlink, claro, que se pagan por separado).

El Módulo onlyOwner: Aprendí a usar modificadores como onlyOwner para restringir funciones críticas (como endLottery()) a la persona que desplegó el contrato (yo, por supuesto). ¡Y lo más importante, aprendí a definir y usar correctamente la variable del owner, evitando ese molesto error de sintaxis address()!

🚀 Cómo Jugar (Si Quieres Probarlo)
Si estás en una red de prueba (Sepolia, Mumbai, etc.), así es como funciona mi creación:

Despliegue: Despliego el contrato, proporcionando las 4 variables sagradas (VRF Coordinator, Key Hash, Subscription ID y la Entry Fee en Wei).

Entrar: Los jugadores llaman a enterLottery() y envían la cantidad mínima de ETH requerida (i_entryFee). Sus direcciones se añaden al array s_players.

Sortear (¡Mi Rol!): Yo (el owner) llamo a endLottery(). El contrato se congela en modo CALCULATING_WINNER y pide un número a Chainlink.

Resultado: Después de unos segundos/minutos, el número aleatorio llega a fulfillRandomWords().

¡El Ganador! La función usa la fórmula ganadorIndex = randomNumber % s_players.length para seleccionar a un afortunado. Se le transfiere el premio y el contrato se reinicia (borra la lista de jugadores y vuelve a OPEN).

¡Listo! Es una lotería completamente descentralizada, justa y funcional. Ahora, ¿quién quiere ser millonario? 😉