# Constitución de AireLibre Ecuador

Versión 1.0 · 08/12/2026. Reúne las reglas ya acordadas del proyecto. Esta
separación documental se realiza después de la implementación; no acredita
ejecución de Spec Kit ni existencia de este archivo antes del código.

1. **Alcance:** comparar históricos para planificar actividades. No ofrecer
   pronósticos diarios, probabilidades inventadas ni garantías de seguridad.
   Login, pagos, mapas y chatbot requieren una nueva decisión de alcance.
2. **Arquitectura:** presentación y adaptadores dependen del dominio. El dominio
   no importa Flutter, HTTP ni SQLite. Las vistas reciben lógica y contratos;
   `main.dart` compone implementaciones. Aplicar SOLID proporcionalmente.
3. **Datos:** preservar procedencia, unidades y cobertura NASA. Faltante no es
   cero. Renovar históricos no altera la evidencia archivada de planes.
4. **Calidad:** probar reglas críticas y flujo principal, con formato y análisis
   limpios. Flutter 3.47.1 / Dart 3.13.1, dependencias bloqueadas y controles
   indicados en AGENTS.md.
5. **Seguridad:** sin secretos, datos personales reales ni material privado del
   profesor en Git. Validar entradas, parametrizar SQL y revisar dependencias.
   Los permisos efectivos de herramientas se verifican, no se presuponen.
6. **Colaboración:** ramas `codex/*`; integrar en `main` por PR, revisión del
   compañero y CI verde. Hook local no reemplaza protección remota.
7. **Autoría:** declarar IA, errores y verificación real. Cada integrante debe
   explicar cualquier función: propósito, entradas, salida y errores. Una
   prueba automática no acredita comprensión humana.
8. **Cambios:** mantener requisitos, plan y aceptación coherentes; conservar
   decisiones sustituidas como historia. No inventar aprobaciones, ejecuciones,
   releases ni secuencias TDD retroactivas.

Entrada del proceso: [índice SDD](../../spec/README.md).
