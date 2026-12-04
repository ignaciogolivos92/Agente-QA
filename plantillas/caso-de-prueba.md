# Caso de prueba

Cada caso se escribe con estas cuatro secciones, en este orden. Al final de cada sección va su fuente entre paréntesis (documento y sección, ticket, captura o "Observado" con su evidencia). Si algo no sale del material, se marca como pendiente: no se inventa.

---

**Acción**
CP-<MÓDULO>-NN: <qué se valida, en una frase: la regla o funcionalidad y el límite que se prueba> (<fuente>)

**Datos**
<Módulo o ruta de navegación (Menú → Submenú), rol o cuenta, y los datos que necesita el caso: registros existentes, valores de ejemplo, configuración. Sin credenciales: esas van en .env.<app>.> (<fuente>)

**Resultado esperado**
<Qué debe hacer el sistema en cada variante: qué permite y qué bloquea, con los valores concretos (ej. `1,5` permitido; `0,5` y `0,8` bloqueados) y el mensaje esperado si la fuente lo dice.> (<fuente>)

**Pasos de ejecución**
1.- <Ingresar a Menú → Submenú y preparar el punto de partida.>
2.- <Ingresar el valor que no debe aceptarse (ej. `0,5`) y verificar que el sistema lo impide o muestra la restricción.>
3.- <Ingresar el valor que sí debe aceptarse (ej. `1,2`) y comprobar que permite avanzar.>
4.- <Repetir en las otras variantes o módulos que cubre el caso, si aplica.>

---

## Ejemplo

**Acción**
CP-115: Validación de cantidad mínima de cuotas a rescatar (>= 1) bloqueando rescates fraccionarios menores a 1 en FFMM y FFII (image_38378a.png)

**Datos**
Módulos Custodia → Mis Fondos Mutuos (FFMM) y Fondos Internacionales (FFII). Cuenta con cuotas en tenencia (ej. 1,5 cuotas o 0,8 cuotas). Lógica de rescate homologada con el sitio web. (image_38378a.png)

**Resultado esperado**
El sistema permite solicitar el rescate de cantidades iguales o superiores a 1 cuota (ej. `1,5` cuotas), pero bloquea y no permite ejecutar rescates cuando la cantidad ingresada o disponible es menor a 1 cuota (ej. `0,5` o `0,8` cuotas), replicando exactamente la regla de negocio del portal web. (image_38378a.png)

**Pasos de ejecución**
1.- Ingresar a Custodia → Fondos Mutuos y seleccionar un fondo con tenencia vigente para iniciar un rescate.
2.- Ingresar una cantidad fraccionada menor a 1 cuota (ej. `0,5`) y verificar que el sistema impide continuar o muestra la restricción correspondiente.
3.- Ingresar una cantidad mayor o igual a 1 cuota con decimales (ej. `1,2`) y comprobar que permite avanzar en el rescate.
4.- Repetir el mismo procedimiento en Fondos Internacionales (FFII) probando valores menores a 1 (`0,X`) versus mayores o iguales a 1 (`1,X`), confirmando la homologación con la web. (image_38378a.png)

---

## Al ejecutarlo

Estos campos se completan en el registro `conocimiento/<app>/casos.csv` (y en el entregable, como tabla de resultados):

| Campo | Valor |
|---|---|
| Tipo | Funcional / Validación / Negativo / Límite / Permisos / Usabilidad |
| Prioridad | Alta / Media / Baja |
| Resultado obtenido | Lo que pasó, con los valores concretos |
| Evidencia | Captura, log o archivo (`evidencias/<app>/<fecha>/...`) |
| Estado | Sin ejecutar / Aprobado / Fallido / Bloqueado / Sin evidencia |
