a!localVariables(local!esHistPiloto:a!defaultValue(ri!esHistPiloto,false),
a!localVariables(
  local!pagingInfo: a!pagingInfo(
    startIndex: 1,
    batchSize: 10,
    sort: {
      a!sortInfo(
        field: 'recordType!{696285d3-cb21-4f27-adce-66354ebf2b89}SCA2 Tarea.fields.{82a6a3b4-5afe-4dd3-a7f3-46f806490910}id',
        ascending: false
      )
    }
  ),
  local!q: if(local!esHistPiloto, a!localVariables(local!historicoPiloto:a!queryRecordType(
    recordType: 'recordType!{236c22e1-f0fb-4186-b235-72c3397b5241}SCA2 Tarea Hist',
    filters: a!queryLogicalExpression(
      operator: "AND",
      filters: {
        a!queryFilter(
          field: 'recordType!{236c22e1-f0fb-4186-b235-72c3397b5241}SCA2 Tarea Hist.fields.{c266d3ba-4963-4d00-a167-66e46d87b0d0}idSolicitud',
          operator: "=",
          value: if(
            a!isNullOrEmpty(ri!idSolicitud),
            "\u0001",
            ri!idSolicitud
          )
        )
      }
    ),
    fields: {
      'recordType!{236c22e1-f0fb-4186-b235-72c3397b5241}SCA2 Tarea Hist.fields.{f824d911-30eb-4329-a43b-3921fa3ab9eb}id',
      'recordType!{236c22e1-f0fb-4186-b235-72c3397b5241}SCA2 Tarea Hist.fields.{c266d3ba-4963-4d00-a167-66e46d87b0d0}idSolicitud',
      'recordType!{236c22e1-f0fb-4186-b235-72c3397b5241}SCA2 Tarea Hist.fields.{cebc2e55-95fc-47d1-b92d-d7cca3b24bc5}nombreTarea',
      'recordType!{236c22e1-f0fb-4186-b235-72c3397b5241}SCA2 Tarea Hist.fields.{12fe3737-04f5-47c9-b4ed-d152ba2e42ee}tipo',
      'recordType!{236c22e1-f0fb-4186-b235-72c3397b5241}SCA2 Tarea Hist.fields.{c6049978-a256-4618-9c15-8bf2257c5800}estado',
      'recordType!{236c22e1-f0fb-4186-b235-72c3397b5241}SCA2 Tarea Hist.fields.{b342574d-bdcb-42e1-9a19-900e2c4ea7d1}asignadoA',
      'recordType!{236c22e1-f0fb-4186-b235-72c3397b5241}SCA2 Tarea Hist.fields.{a8373f21-80cd-4778-a006-dcaf287296ad}grupo',
      'recordType!{236c22e1-f0fb-4186-b235-72c3397b5241}SCA2 Tarea Hist.fields.{a699907e-5197-4c27-9a3e-f08907edc876}fechaCaducidad'
    },
    pagingInfo: local!pagingInfo,
    fetchTotalCount: true
  ), a!update(local!historicoPiloto, "data", a!forEach(items:local!historicoPiloto.data, expression:'recordType!{696285d3-cb21-4f27-adce-66354ebf2b89}SCA2 Tarea'('recordType!{696285d3-cb21-4f27-adce-66354ebf2b89}SCA2 Tarea.fields.{82a6a3b4-5afe-4dd3-a7f3-46f806490910}id':index(fv!item,'recordType!{236c22e1-f0fb-4186-b235-72c3397b5241}SCA2 Tarea Hist.fields.{f824d911-30eb-4329-a43b-3921fa3ab9eb}id',null),
'recordType!{696285d3-cb21-4f27-adce-66354ebf2b89}SCA2 Tarea.fields.{32e5a534-ad1a-4f96-b824-41690f0aba43}idSolicitud':index(fv!item,'recordType!{236c22e1-f0fb-4186-b235-72c3397b5241}SCA2 Tarea Hist.fields.{c266d3ba-4963-4d00-a167-66e46d87b0d0}idSolicitud',null),
'recordType!{696285d3-cb21-4f27-adce-66354ebf2b89}SCA2 Tarea.fields.{dcf12abd-ff89-48aa-955b-9d099c4ff24a}numPoliza':index(fv!item,'recordType!{236c22e1-f0fb-4186-b235-72c3397b5241}SCA2 Tarea Hist.fields.{9a4022b9-c640-4610-a202-6e87f20014e4}numPoliza',null),
'recordType!{696285d3-cb21-4f27-adce-66354ebf2b89}SCA2 Tarea.fields.{892f047d-1737-4a64-9c7e-81e0ff00b563}nombreTarea':index(fv!item,'recordType!{236c22e1-f0fb-4186-b235-72c3397b5241}SCA2 Tarea Hist.fields.{cebc2e55-95fc-47d1-b92d-d7cca3b24bc5}nombreTarea',null),
'recordType!{696285d3-cb21-4f27-adce-66354ebf2b89}SCA2 Tarea.fields.{1a10cef3-4704-407c-8c2d-5ff372a15121}tipo':index(fv!item,'recordType!{236c22e1-f0fb-4186-b235-72c3397b5241}SCA2 Tarea Hist.fields.{12fe3737-04f5-47c9-b4ed-d152ba2e42ee}tipo',null),
'recordType!{696285d3-cb21-4f27-adce-66354ebf2b89}SCA2 Tarea.fields.{e7be363c-399e-48a5-9242-3b2a65680f0f}estado':index(fv!item,'recordType!{236c22e1-f0fb-4186-b235-72c3397b5241}SCA2 Tarea Hist.fields.{c6049978-a256-4618-9c15-8bf2257c5800}estado',null),
'recordType!{696285d3-cb21-4f27-adce-66354ebf2b89}SCA2 Tarea.fields.{b06d9250-9260-4788-87f1-041d09d9ac86}proceso':index(fv!item,'recordType!{236c22e1-f0fb-4186-b235-72c3397b5241}SCA2 Tarea Hist.fields.{5d6e1472-0a0b-4823-ab4f-845caeec94cd}proceso',null),
'recordType!{696285d3-cb21-4f27-adce-66354ebf2b89}SCA2 Tarea.fields.{d030a7c6-ad29-42ee-935f-f2b898834ae7}propietario':index(fv!item,'recordType!{236c22e1-f0fb-4186-b235-72c3397b5241}SCA2 Tarea Hist.fields.{e282162c-75a8-49d3-8275-f65774935c65}propietario',null),
'recordType!{696285d3-cb21-4f27-adce-66354ebf2b89}SCA2 Tarea.fields.{ca504656-ecb9-4d9a-9930-639d875198fb}asignadoA':index(fv!item,'recordType!{236c22e1-f0fb-4186-b235-72c3397b5241}SCA2 Tarea Hist.fields.{b342574d-bdcb-42e1-9a19-900e2c4ea7d1}asignadoA',null),
'recordType!{696285d3-cb21-4f27-adce-66354ebf2b89}SCA2 Tarea.fields.{07a5e61d-e9af-47dd-8e7d-293ce1ff7a00}grupo':index(fv!item,'recordType!{236c22e1-f0fb-4186-b235-72c3397b5241}SCA2 Tarea Hist.fields.{a8373f21-80cd-4778-a006-dcaf287296ad}grupo',null),
'recordType!{696285d3-cb21-4f27-adce-66354ebf2b89}SCA2 Tarea.fields.{1fdfaf95-abc2-47ce-b6bd-651b72d09bef}prioridad':index(fv!item,'recordType!{236c22e1-f0fb-4186-b235-72c3397b5241}SCA2 Tarea Hist.fields.{56245236-8556-43ca-8a9e-c6e80de1b38e}prioridad',null),
'recordType!{696285d3-cb21-4f27-adce-66354ebf2b89}SCA2 Tarea.fields.{b563186d-85c1-43ca-b9ec-74548e606e12}fechaCreacion':index(fv!item,'recordType!{236c22e1-f0fb-4186-b235-72c3397b5241}SCA2 Tarea Hist.fields.{57827ff0-bcbf-4f5d-99f2-1b4934160973}fechaCreacion',null),
'recordType!{696285d3-cb21-4f27-adce-66354ebf2b89}SCA2 Tarea.fields.{9630cc5f-a395-4247-9fa1-5eaf51984c08}fechaCaducidad':index(fv!item,'recordType!{236c22e1-f0fb-4186-b235-72c3397b5241}SCA2 Tarea Hist.fields.{a699907e-5197-4c27-9a3e-f08907edc876}fechaCaducidad',null),
'recordType!{696285d3-cb21-4f27-adce-66354ebf2b89}SCA2 Tarea.fields.{fbf2e73f-38cb-4db5-abf6-50d8b7392118}fechaCaptura':index(fv!item,'recordType!{236c22e1-f0fb-4186-b235-72c3397b5241}SCA2 Tarea Hist.fields.{710a8481-799d-46e4-90f3-2b51023a5837}fechaCaptura',null),
'recordType!{696285d3-cb21-4f27-adce-66354ebf2b89}SCA2 Tarea.fields.{ba1b2a33-3e00-4e18-96bf-d3cfd74f342b}fechaCierre':index(fv!item,'recordType!{236c22e1-f0fb-4186-b235-72c3397b5241}SCA2 Tarea Hist.fields.{137bf403-1043-47c9-97a2-2c6d03075ce2}fechaCierre',null),
'recordType!{696285d3-cb21-4f27-adce-66354ebf2b89}SCA2 Tarea.fields.{c2342291-e07f-457b-9f1b-311b528a9cc6}dueEnviado':index(fv!item,'recordType!{236c22e1-f0fb-4186-b235-72c3397b5241}SCA2 Tarea Hist.fields.{2df7f9f0-c75f-47c0-9779-21eb12981fa2}dueEnviado',null),
'recordType!{696285d3-cb21-4f27-adce-66354ebf2b89}SCA2 Tarea.fields.{90ecf1b6-4da4-477f-923b-d4ad9431fa98}tokenTarea':index(fv!item,'recordType!{236c22e1-f0fb-4186-b235-72c3397b5241}SCA2 Tarea Hist.fields.{831a7011-854f-4a90-8abe-544b7de8145c}tokenTarea',null))))), a!queryRecordType(
    recordType: 'recordType!{696285d3-cb21-4f27-adce-66354ebf2b89}SCA2 Tarea',
    filters: a!queryLogicalExpression(
      operator: "AND",
      filters: {
        a!queryFilter(
          field: 'recordType!{696285d3-cb21-4f27-adce-66354ebf2b89}SCA2 Tarea.fields.{32e5a534-ad1a-4f96-b824-41690f0aba43}idSolicitud',
          operator: "=",
          value: if(
            a!isNullOrEmpty(ri!idSolicitud),
            "\u0001",
            ri!idSolicitud
          )
        )
      }
    ),
    fields: {
      'recordType!{696285d3-cb21-4f27-adce-66354ebf2b89}SCA2 Tarea.fields.{82a6a3b4-5afe-4dd3-a7f3-46f806490910}id',
      'recordType!{696285d3-cb21-4f27-adce-66354ebf2b89}SCA2 Tarea.fields.{32e5a534-ad1a-4f96-b824-41690f0aba43}idSolicitud',
      'recordType!{696285d3-cb21-4f27-adce-66354ebf2b89}SCA2 Tarea.fields.{892f047d-1737-4a64-9c7e-81e0ff00b563}nombreTarea',
      'recordType!{696285d3-cb21-4f27-adce-66354ebf2b89}SCA2 Tarea.fields.{1a10cef3-4704-407c-8c2d-5ff372a15121}tipo',
      'recordType!{696285d3-cb21-4f27-adce-66354ebf2b89}SCA2 Tarea.fields.{e7be363c-399e-48a5-9242-3b2a65680f0f}estado',
      'recordType!{696285d3-cb21-4f27-adce-66354ebf2b89}SCA2 Tarea.fields.{ca504656-ecb9-4d9a-9930-639d875198fb}asignadoA',
      'recordType!{696285d3-cb21-4f27-adce-66354ebf2b89}SCA2 Tarea.fields.{07a5e61d-e9af-47dd-8e7d-293ce1ff7a00}grupo',
      'recordType!{696285d3-cb21-4f27-adce-66354ebf2b89}SCA2 Tarea.fields.{9630cc5f-a395-4247-9fa1-5eaf51984c08}fechaCaducidad'
    },
    pagingInfo: local!pagingInfo,
    fetchTotalCount: true
  )),
  local!hecho: false,
  /* R42-A: COMPROBAR AHORA fuerza la relectura inmediata de las consultas de espera */
  local!comprobarAhora: 0,
  local!anularPulsado: false,
  local!comprobandoInduccion: false,
  /* Redirección tras ACEPTAR (paridad SCA: la mecanización se abre en la misma cadena): pantalla/tarea locales, sin depender de los parámetros de URL del site */
  local!pantallaTras,
  local!pantallaActual: a!match(
    value: a!defaultValue(
      local!pantallaTras,
      tostring(ri!tipoAccion)
    ),
    equals: cons!SCA2_TXT_ACCION_AUTORIZACION,
    then: cons!SCA2_TXT_ACCION_AUTORIZACION,
    equals: "AUTORIZACION NIVEL 2",
    then: cons!SCA2_TXT_ACCION_AUTORIZACION,
    equals: "AUTORIZACION NIVEL 3",
    then: cons!SCA2_TXT_ACCION_AUTORIZACION,
    equals: cons!SCA2_TXT_ACCION_ACCIONES_ADMINISTRATIVAS,
    then: "ACC ADM",
    equals: "ACCIONES ADMINISTRATIVAS NIVEL 2",
    then: "ACC ADM",
    equals: "ACCIONES ADMINISTRATIVAS NIVEL 3",
    then: "ACC ADM",
    equals: "ACC ADM",
    then: "ACC ADM",
    equals: cons!SCA2_TXT_ACCION_CONTRAANULAR,
    then: cons!SCA2_TXT_ACCION_CONTRA_ANULAR,
    equals: cons!SCA2_TXT_ACCION_CONTRA_ANULAR,
    then: cons!SCA2_TXT_ACCION_CONTRA_ANULAR,
    equals: "CONTRA ANULAR NIVEL 2",
    then: cons!SCA2_TXT_ACCION_CONTRA_ANULAR,
    equals: "CONTRA ANULAR NIVEL 3",
    then: cons!SCA2_TXT_ACCION_CONTRA_ANULAR,
    equals: cons!SCA2_TXT_ACCION_MECANIZAR,
    then: "MECANIZACION",
    equals: "MECANIZAR NIVEL 2",
    then: "MECANIZACION",
    equals: "MECANIZAR NIVEL 3",
    then: "MECANIZACION",
    equals: "MECANIZACION",
    then: "MECANIZACION",
    equals: cons!SCA2_TXT_CONTACTO_VERTI,
    then: cons!SCA2_TXT_CONTACTO_VERTI,
    equals: "INDUCCION",
    then: "INDUCCION",
    default: ""
  ),
  local!idTareaTras,
  /* [R9-B B5/B7-SI24] nivel, estado y subperfil (motor) de la solicitud para decidir si se puede Completar la tarea */
  local!solR9B: index(
    index(
      if(local!esHistPiloto, a!localVariables(local!historicoPiloto:a!queryRecordType(
        recordType: 'recordType!{3af38605-67f3-4f9e-971c-7fd784e69d87}SCA2 Solicitud Hist',
        filters: a!queryLogicalExpression(
          operator: "AND",
          filters: {
            a!queryFilter(
              field: 'recordType!{3af38605-67f3-4f9e-971c-7fd784e69d87}SCA2 Solicitud Hist.fields.{d60c2f2e-2350-449b-9e99-6cf1f99d416a}idSolicitud',
              operator: "=",
              value: a!defaultValue(ri!idSolicitud, "#")
            )
          }
        ),
        fields: {
          'recordType!{3af38605-67f3-4f9e-971c-7fd784e69d87}SCA2 Solicitud Hist.fields.{47bee02b-c64d-4853-ba1e-6e8b094283f8}estadoSolicitud',
          'recordType!{3af38605-67f3-4f9e-971c-7fd784e69d87}SCA2 Solicitud Hist.fields.{2127cbed-7bdd-45d1-a9df-d8570d6949ae}nivelIntervencion'
        },
        pagingInfo: a!pagingInfo(startIndex: 1, batchSize: 1),
        fetchTotalCount: false
      ), a!update(local!historicoPiloto, "data", a!forEach(items:local!historicoPiloto.data, expression:'recordType!{c531595c-c3b5-454c-a355-8145e7e27e9a}SCA2 Solicitud'('recordType!{c531595c-c3b5-454c-a355-8145e7e27e9a}SCA2 Solicitud.fields.{11313fc1-239e-4e39-9a00-d8494bcd63c2}id':index(fv!item,'recordType!{3af38605-67f3-4f9e-971c-7fd784e69d87}SCA2 Solicitud Hist.fields.{9920c5fb-b429-4b80-9269-f72bdaee1ea8}id',null),
'recordType!{c531595c-c3b5-454c-a355-8145e7e27e9a}SCA2 Solicitud.fields.{f2b6f90b-183b-493e-81c1-d1dd65a6cbd9}idSolicitud':index(fv!item,'recordType!{3af38605-67f3-4f9e-971c-7fd784e69d87}SCA2 Solicitud Hist.fields.{d60c2f2e-2350-449b-9e99-6cf1f99d416a}idSolicitud',null),
'recordType!{c531595c-c3b5-454c-a355-8145e7e27e9a}SCA2 Solicitud.fields.{ea9a37fd-f033-4f83-ad3d-55d6d4a8ae7b}numPoliza':index(fv!item,'recordType!{3af38605-67f3-4f9e-971c-7fd784e69d87}SCA2 Solicitud Hist.fields.{26319114-e070-4ce3-83ee-95dfb6fbab5b}numPoliza',null),
'recordType!{c531595c-c3b5-454c-a355-8145e7e27e9a}SCA2 Solicitud.fields.{65f4378b-cf90-4761-b1d0-16ace177a82c}estadoSolicitud':index(fv!item,'recordType!{3af38605-67f3-4f9e-971c-7fd784e69d87}SCA2 Solicitud Hist.fields.{47bee02b-c64d-4853-ba1e-6e8b094283f8}estadoSolicitud',null),
'recordType!{c531595c-c3b5-454c-a355-8145e7e27e9a}SCA2 Solicitud.fields.{b32247b9-b752-4358-8764-f21df479a82a}interfazActiva':index(fv!item,'recordType!{3af38605-67f3-4f9e-971c-7fd784e69d87}SCA2 Solicitud Hist.fields.{3aa9d6df-4b99-4037-824b-453b37779f73}interfazActiva',null),
'recordType!{c531595c-c3b5-454c-a355-8145e7e27e9a}SCA2 Solicitud.fields.{074b8e94-466e-4e45-8fed-074610396bed}procesoActivo':index(fv!item,'recordType!{3af38605-67f3-4f9e-971c-7fd784e69d87}SCA2 Solicitud Hist.fields.{4272a33f-e815-4248-9cff-88b36ccc2ea6}procesoActivo',null),
'recordType!{c531595c-c3b5-454c-a355-8145e7e27e9a}SCA2 Solicitud.fields.{aeee7621-eaba-483d-b87c-e32730176d31}estadoTarea':index(fv!item,'recordType!{3af38605-67f3-4f9e-971c-7fd784e69d87}SCA2 Solicitud Hist.fields.{ad8b316f-6bb8-45d1-b141-b824d55a1964}estadoTarea',null),
'recordType!{c531595c-c3b5-454c-a355-8145e7e27e9a}SCA2 Solicitud.fields.{3f50e032-f5da-44d7-837c-29ed11f7064b}nodoRelanzar':index(fv!item,'recordType!{3af38605-67f3-4f9e-971c-7fd784e69d87}SCA2 Solicitud Hist.fields.{3e450a77-bdae-4c3d-b2c8-b59969e27c55}nodoRelanzar',null),
'recordType!{c531595c-c3b5-454c-a355-8145e7e27e9a}SCA2 Solicitud.fields.{fad83e30-ced2-4e14-8f03-0c240ead306c}error':index(fv!item,'recordType!{3af38605-67f3-4f9e-971c-7fd784e69d87}SCA2 Solicitud Hist.fields.{c3bd2dcf-af16-4d57-8b46-143491e67744}error',null),
'recordType!{c531595c-c3b5-454c-a355-8145e7e27e9a}SCA2 Solicitud.fields.{dc8d61d0-c1b8-49db-bba2-56d335cb89c5}prioridadTarea':index(fv!item,'recordType!{3af38605-67f3-4f9e-971c-7fd784e69d87}SCA2 Solicitud Hist.fields.{a541d665-be6e-48d0-af04-fbec5ccd594c}prioridadTarea',null),
'recordType!{c531595c-c3b5-454c-a355-8145e7e27e9a}SCA2 Solicitud.fields.{d7ef3591-6cc4-4094-9ebf-878665a93660}caducidadTarea':index(fv!item,'recordType!{3af38605-67f3-4f9e-971c-7fd784e69d87}SCA2 Solicitud Hist.fields.{fd844a43-02f0-4927-81b7-d1dc8dbbe8a8}caducidadTarea',null),
'recordType!{c531595c-c3b5-454c-a355-8145e7e27e9a}SCA2 Solicitud.fields.{6da95481-fa80-4768-9b86-2fae6259874e}nivelIntervencion':index(fv!item,'recordType!{3af38605-67f3-4f9e-971c-7fd784e69d87}SCA2 Solicitud Hist.fields.{2127cbed-7bdd-45d1-a9df-d8570d6949ae}nivelIntervencion',null),
'recordType!{c531595c-c3b5-454c-a355-8145e7e27e9a}SCA2 Solicitud.fields.{6117c6fa-c350-4877-b742-f11225ec3df0}fecInicioNivel':index(fv!item,'recordType!{3af38605-67f3-4f9e-971c-7fd784e69d87}SCA2 Solicitud Hist.fields.{8a94f4ab-7689-455e-9449-8348eee8bd6c}fecInicioNivel',null),
'recordType!{c531595c-c3b5-454c-a355-8145e7e27e9a}SCA2 Solicitud.fields.{138ed76e-bc1d-498e-a638-acef5440d937}fechaDietario':index(fv!item,'recordType!{3af38605-67f3-4f9e-971c-7fd784e69d87}SCA2 Solicitud Hist.fields.{ba60476c-81bd-426a-bb42-82610ee7d720}fechaDietario',null),
'recordType!{c531595c-c3b5-454c-a355-8145e7e27e9a}SCA2 Solicitud.fields.{db73fd3a-313e-428b-8c9a-7162787fc996}contadorPosponer':index(fv!item,'recordType!{3af38605-67f3-4f9e-971c-7fd784e69d87}SCA2 Solicitud Hist.fields.{860dfa47-82b8-4c6a-afc6-75f6e71017c3}contadorPosponer',null),
'recordType!{c531595c-c3b5-454c-a355-8145e7e27e9a}SCA2 Solicitud.fields.{0dd20f14-e41a-423d-b5a1-9901b88e2287}mecanizacionRealizada':index(fv!item,'recordType!{3af38605-67f3-4f9e-971c-7fd784e69d87}SCA2 Solicitud Hist.fields.{726b4f98-77ee-40ea-a3b9-4b1207d90603}mecanizacionRealizada',null),
'recordType!{c531595c-c3b5-454c-a355-8145e7e27e9a}SCA2 Solicitud.fields.{fb0a7dae-495d-49c1-b040-ddf38394fa60}tareaCapturada':index(fv!item,'recordType!{3af38605-67f3-4f9e-971c-7fd784e69d87}SCA2 Solicitud Hist.fields.{4aa153e1-86c6-4801-a6cd-e56e2fba2c49}tareaCapturada',null),
'recordType!{c531595c-c3b5-454c-a355-8145e7e27e9a}SCA2 Solicitud.fields.{dd94a46e-c889-419b-ba40-8f8283ef392f}argumentoPositivo':index(fv!item,'recordType!{3af38605-67f3-4f9e-971c-7fd784e69d87}SCA2 Solicitud Hist.fields.{b62b3b72-ad66-49c0-a871-621906d74d99}argumentoPositivo',null),
'recordType!{c531595c-c3b5-454c-a355-8145e7e27e9a}SCA2 Solicitud.fields.{46dfef27-b99b-495b-b839-e9fa869c3b8e}isPolizaPrra':index(fv!item,'recordType!{3af38605-67f3-4f9e-971c-7fd784e69d87}SCA2 Solicitud Hist.fields.{09d8a927-bc4e-4793-a8ed-450dbf7a24db}isPolizaPrra',null),
'recordType!{c531595c-c3b5-454c-a355-8145e7e27e9a}SCA2 Solicitud.fields.{ae9c1bac-069e-40a4-a0c0-0bc0d805892a}dueEnviado':index(fv!item,'recordType!{3af38605-67f3-4f9e-971c-7fd784e69d87}SCA2 Solicitud Hist.fields.{27d1d581-78b3-4ce4-a6e2-e2bf77cfeec8}dueEnviado',null),
'recordType!{c531595c-c3b5-454c-a355-8145e7e27e9a}SCA2 Solicitud.fields.{84d0c156-6f5c-4b94-a489-36d1c9394c38}transactionId':index(fv!item,'recordType!{3af38605-67f3-4f9e-971c-7fd784e69d87}SCA2 Solicitud Hist.fields.{105db679-d8cb-46da-bbd4-83dd1599c988}transactionId',null),
'recordType!{c531595c-c3b5-454c-a355-8145e7e27e9a}SCA2 Solicitud.fields.{425684ff-66e8-4c2a-a9dd-254a071d3ecd}grupoAsignacion':index(fv!item,'recordType!{3af38605-67f3-4f9e-971c-7fd784e69d87}SCA2 Solicitud Hist.fields.{c4fefe4d-d35b-429e-83e6-0596f6135375}grupoAsignacion',null),
'recordType!{c531595c-c3b5-454c-a355-8145e7e27e9a}SCA2 Solicitud.fields.{5d15e326-5905-49b6-a9f4-6e140c09d133}canal':index(fv!item,'recordType!{3af38605-67f3-4f9e-971c-7fd784e69d87}SCA2 Solicitud Hist.fields.{0c691a08-c072-4b58-a143-8317d56bb792}canal',null),
'recordType!{c531595c-c3b5-454c-a355-8145e7e27e9a}SCA2 Solicitud.fields.{8b32dc7a-4e4d-47e5-8903-59604b977405}idioma':index(fv!item,'recordType!{3af38605-67f3-4f9e-971c-7fd784e69d87}SCA2 Solicitud Hist.fields.{ca873221-119d-46b1-a3fd-071fa7e48280}idioma',null),
'recordType!{c531595c-c3b5-454c-a355-8145e7e27e9a}SCA2 Solicitud.fields.{be986745-0506-47e0-b66b-5cefbec9c442}idNegocio':index(fv!item,'recordType!{3af38605-67f3-4f9e-971c-7fd784e69d87}SCA2 Solicitud Hist.fields.{5aedbd61-65f8-4984-b148-ae278ec72e49}idNegocio',null),
'recordType!{c531595c-c3b5-454c-a355-8145e7e27e9a}SCA2 Solicitud.fields.{d6ef36c6-9cde-420b-b5b0-ee475bede827}rol':index(fv!item,'recordType!{3af38605-67f3-4f9e-971c-7fd784e69d87}SCA2 Solicitud Hist.fields.{35343d93-226f-4824-ba68-d74fdb65708a}rol',null),
'recordType!{c531595c-c3b5-454c-a355-8145e7e27e9a}SCA2 Solicitud.fields.{ed8367f4-e16c-41fc-88c3-da2cc19d6ef6}usuario':index(fv!item,'recordType!{3af38605-67f3-4f9e-971c-7fd784e69d87}SCA2 Solicitud Hist.fields.{0268c5ff-8ff1-4b52-9e07-0bd573b57bda}usuario',null),
'recordType!{c531595c-c3b5-454c-a355-8145e7e27e9a}SCA2 Solicitud.fields.{9d6f5168-2056-4295-957e-68ad26d6a2b9}origenPoliza':index(fv!item,'recordType!{3af38605-67f3-4f9e-971c-7fd784e69d87}SCA2 Solicitud Hist.fields.{e34b7809-e66a-4534-88e6-db2baa4abff9}origenPoliza',null),
'recordType!{c531595c-c3b5-454c-a355-8145e7e27e9a}SCA2 Solicitud.fields.{2242a3b0-3166-45d7-91fc-3082f21a1a34}lineaNegocio':index(fv!item,'recordType!{3af38605-67f3-4f9e-971c-7fd784e69d87}SCA2 Solicitud Hist.fields.{23a23967-1c4c-41d7-92aa-90f8d47d23d6}lineaNegocio',null),
'recordType!{c531595c-c3b5-454c-a355-8145e7e27e9a}SCA2 Solicitud.fields.{d32d5c9b-a039-4d69-806b-fee81ce5efa3}version':index(fv!item,'recordType!{3af38605-67f3-4f9e-971c-7fd784e69d87}SCA2 Solicitud Hist.fields.{f1e14a47-e5e5-4a43-80c7-7c87e25378ce}version',null),
'recordType!{c531595c-c3b5-454c-a355-8145e7e27e9a}SCA2 Solicitud.fields.{9bb58055-b089-4aa6-8943-b78a208d1b73}bloqueadoPor':index(fv!item,'recordType!{3af38605-67f3-4f9e-971c-7fd784e69d87}SCA2 Solicitud Hist.fields.{06f5e151-0521-4541-bda1-07081254bba2}bloqueadoPor',null),
'recordType!{c531595c-c3b5-454c-a355-8145e7e27e9a}SCA2 Solicitud.fields.{129dd70b-a733-40f0-ba25-da46ddf454af}bloqueadoHasta':index(fv!item,'recordType!{3af38605-67f3-4f9e-971c-7fd784e69d87}SCA2 Solicitud Hist.fields.{8de50f7e-2408-49ce-a0f3-3f5e2ed52fa2}bloqueadoHasta',null),
'recordType!{c531595c-c3b5-454c-a355-8145e7e27e9a}SCA2 Solicitud.fields.{2d136e05-3f57-41af-8032-6bc068152d14}createdBy':index(fv!item,'recordType!{3af38605-67f3-4f9e-971c-7fd784e69d87}SCA2 Solicitud Hist.fields.{a2caafc3-fdfe-422b-98f1-12e886dab901}createdBy',null),
'recordType!{c531595c-c3b5-454c-a355-8145e7e27e9a}SCA2 Solicitud.fields.{331a1fda-174e-4caf-976e-0e259856800f}createdAt':index(fv!item,'recordType!{3af38605-67f3-4f9e-971c-7fd784e69d87}SCA2 Solicitud Hist.fields.{d3f3bd95-d18d-49f6-bcaf-766f13109058}createdAt',null),
'recordType!{c531595c-c3b5-454c-a355-8145e7e27e9a}SCA2 Solicitud.fields.{41c5ec10-c74b-4893-8e96-ea45a27ec75b}modifiedBy':index(fv!item,'recordType!{3af38605-67f3-4f9e-971c-7fd784e69d87}SCA2 Solicitud Hist.fields.{e18faf83-7edb-4c2b-9780-a0f32f6262de}modifiedBy',null),
'recordType!{c531595c-c3b5-454c-a355-8145e7e27e9a}SCA2 Solicitud.fields.{022e0915-97a9-4742-b07f-1361765eee72}modifiedAt':index(fv!item,'recordType!{3af38605-67f3-4f9e-971c-7fd784e69d87}SCA2 Solicitud Hist.fields.{b566ab6b-ffb0-4804-b65a-d978ad2eec45}modifiedAt',null))))), a!queryRecordType(
        recordType: 'recordType!{c531595c-c3b5-454c-a355-8145e7e27e9a}SCA2 Solicitud',
        filters: a!queryLogicalExpression(
          operator: "AND",
          filters: {
            a!queryFilter(
              field: 'recordType!{c531595c-c3b5-454c-a355-8145e7e27e9a}SCA2 Solicitud.fields.{f2b6f90b-183b-493e-81c1-d1dd65a6cbd9}idSolicitud',
              operator: "=",
              value: a!defaultValue(ri!idSolicitud, "#")
            )
          }
        ),
        fields: {
          'recordType!{c531595c-c3b5-454c-a355-8145e7e27e9a}SCA2 Solicitud.fields.{65f4378b-cf90-4761-b1d0-16ace177a82c}estadoSolicitud',
          'recordType!{c531595c-c3b5-454c-a355-8145e7e27e9a}SCA2 Solicitud.fields.{6da95481-fa80-4768-9b86-2fae6259874e}nivelIntervencion'
        },
        pagingInfo: a!pagingInfo(startIndex: 1, batchSize: 1),
        fetchTotalCount: false
      )),
      "data",
      {}
    ),
    1,
    null
  ),
  local!nivelSol: tostring(
    index(
      local!solR9B,
      'recordType!{c531595c-c3b5-454c-a355-8145e7e27e9a}SCA2 Solicitud.fields.{6da95481-fa80-4768-9b86-2fae6259874e}nivelIntervencion',
      null
    )
  ),
  local!estadoSol: upper(
    a!defaultValue(
      tostring(
        index(
          local!solR9B,
          'recordType!{c531595c-c3b5-454c-a355-8145e7e27e9a}SCA2 Solicitud.fields.{65f4378b-cf90-4761-b1d0-16ace177a82c}estadoSolicitud',
          null
        )
      ),
      ""
    )
  ),
  local!subPerfilSol: tostring(
    index(
      index(
        index(
          if(local!esHistPiloto, a!localVariables(local!historicoPiloto:a!queryRecordType(
            recordType: 'recordType!{dc6fc066-fe86-4fb8-8625-0c2c071035cf}SCA2 Datos Perfiles Pca Hist',
            filters: a!queryLogicalExpression(
              operator: "AND",
              filters: {
                a!queryFilter(
                  field: 'recordType!{dc6fc066-fe86-4fb8-8625-0c2c071035cf}SCA2 Datos Perfiles Pca Hist.fields.{9c953a06-9bda-41fc-b5fb-53c647e3245d}idSolicitud',
                  operator: "=",
                  value: a!defaultValue(ri!idSolicitud, "#")
                )
              }
            ),
            fields: {
              'recordType!{dc6fc066-fe86-4fb8-8625-0c2c071035cf}SCA2 Datos Perfiles Pca Hist.fields.{4cde4cb8-378d-4fdb-a68f-e99a89d89627}codsubperfil'
            },
            pagingInfo: a!pagingInfo(startIndex: 1, batchSize: 1),
            fetchTotalCount: false
          ), a!update(local!historicoPiloto, "data", a!forEach(items:local!historicoPiloto.data, expression:'recordType!{284ca30d-11c7-49ea-9de0-15f2193e8f32}SCA2 Datos Perfiles Pca'('recordType!{284ca30d-11c7-49ea-9de0-15f2193e8f32}SCA2 Datos Perfiles Pca.fields.{fa80684a-4cdb-423d-9a12-ecd133cffc2e}id':index(fv!item,'recordType!{dc6fc066-fe86-4fb8-8625-0c2c071035cf}SCA2 Datos Perfiles Pca Hist.fields.{f881722d-a700-4d35-9921-e6d2137431f8}id',null),
'recordType!{284ca30d-11c7-49ea-9de0-15f2193e8f32}SCA2 Datos Perfiles Pca.fields.{116b0806-8137-44e8-93a6-ae2a50704514}idSolicitud':index(fv!item,'recordType!{dc6fc066-fe86-4fb8-8625-0c2c071035cf}SCA2 Datos Perfiles Pca Hist.fields.{9c953a06-9bda-41fc-b5fb-53c647e3245d}idSolicitud',null),
'recordType!{284ca30d-11c7-49ea-9de0-15f2193e8f32}SCA2 Datos Perfiles Pca.fields.{fe4f7b10-d017-4191-ab3a-3a532f3f9b69}codcompania':index(fv!item,'recordType!{dc6fc066-fe86-4fb8-8625-0c2c071035cf}SCA2 Datos Perfiles Pca Hist.fields.{e5a15cdd-b453-4416-a2ce-c3d4b0d8f2e3}codcompania',null),
'recordType!{284ca30d-11c7-49ea-9de0-15f2193e8f32}SCA2 Datos Perfiles Pca.fields.{e188ba06-83ee-4cad-82f1-c56bf9e79732}codperfil':index(fv!item,'recordType!{dc6fc066-fe86-4fb8-8625-0c2c071035cf}SCA2 Datos Perfiles Pca Hist.fields.{2191867b-4353-4cf8-8e8f-eb37915e2c33}codperfil',null),
'recordType!{284ca30d-11c7-49ea-9de0-15f2193e8f32}SCA2 Datos Perfiles Pca.fields.{9e7da6f2-78d1-4f46-bfdf-ba8fe8a70e10}codsubperfil':index(fv!item,'recordType!{dc6fc066-fe86-4fb8-8625-0c2c071035cf}SCA2 Datos Perfiles Pca Hist.fields.{4cde4cb8-378d-4fdb-a68f-e99a89d89627}codsubperfil',null),
'recordType!{284ca30d-11c7-49ea-9de0-15f2193e8f32}SCA2 Datos Perfiles Pca.fields.{a71794d3-baab-46d5-9fcc-d2d6845cd0ec}nuuma':index(fv!item,'recordType!{dc6fc066-fe86-4fb8-8625-0c2c071035cf}SCA2 Datos Perfiles Pca Hist.fields.{472766ce-2ca9-4648-93aa-f0a9ff955666}nuuma',null))))), a!queryRecordType(
            recordType: 'recordType!{284ca30d-11c7-49ea-9de0-15f2193e8f32}SCA2 Datos Perfiles Pca',
            filters: a!queryLogicalExpression(
              operator: "AND",
              filters: {
                a!queryFilter(
                  field: 'recordType!{284ca30d-11c7-49ea-9de0-15f2193e8f32}SCA2 Datos Perfiles Pca.fields.{116b0806-8137-44e8-93a6-ae2a50704514}idSolicitud',
                  operator: "=",
                  value: a!defaultValue(ri!idSolicitud, "#")
                )
              }
            ),
            fields: {
              'recordType!{284ca30d-11c7-49ea-9de0-15f2193e8f32}SCA2 Datos Perfiles Pca.fields.{9e7da6f2-78d1-4f46-bfdf-ba8fe8a70e10}codsubperfil'
            },
            pagingInfo: a!pagingInfo(startIndex: 1, batchSize: 1),
            fetchTotalCount: false
          )),
          "data",
          {}
        ),
        1,
        null
      ),
      'recordType!{284ca30d-11c7-49ea-9de0-15f2193e8f32}SCA2 Datos Perfiles Pca.fields.{9e7da6f2-78d1-4f46-bfdf-ba8fe8a70e10}codsubperfil',
      null
    )
  ),
  local!procesoActivoSol: a!refreshVariable(
    value: if(
      a!isNullOrEmpty(ri!idSolicitud),
      null,
      tostring(
        index(
          index(
            index(
              if(local!esHistPiloto, a!localVariables(local!historicoPiloto:a!queryRecordType(
                recordType: 'recordType!{3af38605-67f3-4f9e-971c-7fd784e69d87}SCA2 Solicitud Hist',
                filters: a!queryLogicalExpression(
                  operator: "AND",
                  filters: {
                    a!queryFilter(
                      field: 'recordType!{3af38605-67f3-4f9e-971c-7fd784e69d87}SCA2 Solicitud Hist.fields.{d60c2f2e-2350-449b-9e99-6cf1f99d416a}idSolicitud',
                      operator: "=",
                      value: ri!idSolicitud
                    )
                  }
                ),
                fields: {
                  'recordType!{3af38605-67f3-4f9e-971c-7fd784e69d87}SCA2 Solicitud Hist.fields.{4272a33f-e815-4248-9cff-88b36ccc2ea6}procesoActivo'
                },
                pagingInfo: a!pagingInfo(startIndex: 1, batchSize: 1),
                fetchTotalCount: false
              ), a!update(local!historicoPiloto, "data", a!forEach(items:local!historicoPiloto.data, expression:'recordType!{c531595c-c3b5-454c-a355-8145e7e27e9a}SCA2 Solicitud'('recordType!{c531595c-c3b5-454c-a355-8145e7e27e9a}SCA2 Solicitud.fields.{11313fc1-239e-4e39-9a00-d8494bcd63c2}id':index(fv!item,'recordType!{3af38605-67f3-4f9e-971c-7fd784e69d87}SCA2 Solicitud Hist.fields.{9920c5fb-b429-4b80-9269-f72bdaee1ea8}id',null),
'recordType!{c531595c-c3b5-454c-a355-8145e7e27e9a}SCA2 Solicitud.fields.{f2b6f90b-183b-493e-81c1-d1dd65a6cbd9}idSolicitud':index(fv!item,'recordType!{3af38605-67f3-4f9e-971c-7fd784e69d87}SCA2 Solicitud Hist.fields.{d60c2f2e-2350-449b-9e99-6cf1f99d416a}idSolicitud',null),
'recordType!{c531595c-c3b5-454c-a355-8145e7e27e9a}SCA2 Solicitud.fields.{ea9a37fd-f033-4f83-ad3d-55d6d4a8ae7b}numPoliza':index(fv!item,'recordType!{3af38605-67f3-4f9e-971c-7fd784e69d87}SCA2 Solicitud Hist.fields.{26319114-e070-4ce3-83ee-95dfb6fbab5b}numPoliza',null),
'recordType!{c531595c-c3b5-454c-a355-8145e7e27e9a}SCA2 Solicitud.fields.{65f4378b-cf90-4761-b1d0-16ace177a82c}estadoSolicitud':index(fv!item,'recordType!{3af38605-67f3-4f9e-971c-7fd784e69d87}SCA2 Solicitud Hist.fields.{47bee02b-c64d-4853-ba1e-6e8b094283f8}estadoSolicitud',null),
'recordType!{c531595c-c3b5-454c-a355-8145e7e27e9a}SCA2 Solicitud.fields.{b32247b9-b752-4358-8764-f21df479a82a}interfazActiva':index(fv!item,'recordType!{3af38605-67f3-4f9e-971c-7fd784e69d87}SCA2 Solicitud Hist.fields.{3aa9d6df-4b99-4037-824b-453b37779f73}interfazActiva',null),
'recordType!{c531595c-c3b5-454c-a355-8145e7e27e9a}SCA2 Solicitud.fields.{074b8e94-466e-4e45-8fed-074610396bed}procesoActivo':index(fv!item,'recordType!{3af38605-67f3-4f9e-971c-7fd784e69d87}SCA2 Solicitud Hist.fields.{4272a33f-e815-4248-9cff-88b36ccc2ea6}procesoActivo',null),
'recordType!{c531595c-c3b5-454c-a355-8145e7e27e9a}SCA2 Solicitud.fields.{aeee7621-eaba-483d-b87c-e32730176d31}estadoTarea':index(fv!item,'recordType!{3af38605-67f3-4f9e-971c-7fd784e69d87}SCA2 Solicitud Hist.fields.{ad8b316f-6bb8-45d1-b141-b824d55a1964}estadoTarea',null),
'recordType!{c531595c-c3b5-454c-a355-8145e7e27e9a}SCA2 Solicitud.fields.{3f50e032-f5da-44d7-837c-29ed11f7064b}nodoRelanzar':index(fv!item,'recordType!{3af38605-67f3-4f9e-971c-7fd784e69d87}SCA2 Solicitud Hist.fields.{3e450a77-bdae-4c3d-b2c8-b59969e27c55}nodoRelanzar',null),
'recordType!{c531595c-c3b5-454c-a355-8145e7e27e9a}SCA2 Solicitud.fields.{fad83e30-ced2-4e14-8f03-0c240ead306c}error':index(fv!item,'recordType!{3af38605-67f3-4f9e-971c-7fd784e69d87}SCA2 Solicitud Hist.fields.{c3bd2dcf-af16-4d57-8b46-143491e67744}error',null),
'recordType!{c531595c-c3b5-454c-a355-8145e7e27e9a}SCA2 Solicitud.fields.{dc8d61d0-c1b8-49db-bba2-56d335cb89c5}prioridadTarea':index(fv!item,'recordType!{3af38605-67f3-4f9e-971c-7fd784e69d87}SCA2 Solicitud Hist.fields.{a541d665-be6e-48d0-af04-fbec5ccd594c}prioridadTarea',null),
'recordType!{c531595c-c3b5-454c-a355-8145e7e27e9a}SCA2 Solicitud.fields.{d7ef3591-6cc4-4094-9ebf-878665a93660}caducidadTarea':index(fv!item,'recordType!{3af38605-67f3-4f9e-971c-7fd784e69d87}SCA2 Solicitud Hist.fields.{fd844a43-02f0-4927-81b7-d1dc8dbbe8a8}caducidadTarea',null),
'recordType!{c531595c-c3b5-454c-a355-8145e7e27e9a}SCA2 Solicitud.fields.{6da95481-fa80-4768-9b86-2fae6259874e}nivelIntervencion':index(fv!item,'recordType!{3af38605-67f3-4f9e-971c-7fd784e69d87}SCA2 Solicitud Hist.fields.{2127cbed-7bdd-45d1-a9df-d8570d6949ae}nivelIntervencion',null),
'recordType!{c531595c-c3b5-454c-a355-8145e7e27e9a}SCA2 Solicitud.fields.{6117c6fa-c350-4877-b742-f11225ec3df0}fecInicioNivel':index(fv!item,'recordType!{3af38605-67f3-4f9e-971c-7fd784e69d87}SCA2 Solicitud Hist.fields.{8a94f4ab-7689-455e-9449-8348eee8bd6c}fecInicioNivel',null),
'recordType!{c531595c-c3b5-454c-a355-8145e7e27e9a}SCA2 Solicitud.fields.{138ed76e-bc1d-498e-a638-acef5440d937}fechaDietario':index(fv!item,'recordType!{3af38605-67f3-4f9e-971c-7fd784e69d87}SCA2 Solicitud Hist.fields.{ba60476c-81bd-426a-bb42-82610ee7d720}fechaDietario',null),
'recordType!{c531595c-c3b5-454c-a355-8145e7e27e9a}SCA2 Solicitud.fields.{db73fd3a-313e-428b-8c9a-7162787fc996}contadorPosponer':index(fv!item,'recordType!{3af38605-67f3-4f9e-971c-7fd784e69d87}SCA2 Solicitud Hist.fields.{860dfa47-82b8-4c6a-afc6-75f6e71017c3}contadorPosponer',null),
'recordType!{c531595c-c3b5-454c-a355-8145e7e27e9a}SCA2 Solicitud.fields.{0dd20f14-e41a-423d-b5a1-9901b88e2287}mecanizacionRealizada':index(fv!item,'recordType!{3af38605-67f3-4f9e-971c-7fd784e69d87}SCA2 Solicitud Hist.fields.{726b4f98-77ee-40ea-a3b9-4b1207d90603}mecanizacionRealizada',null),
'recordType!{c531595c-c3b5-454c-a355-8145e7e27e9a}SCA2 Solicitud.fields.{fb0a7dae-495d-49c1-b040-ddf38394fa60}tareaCapturada':index(fv!item,'recordType!{3af38605-67f3-4f9e-971c-7fd784e69d87}SCA2 Solicitud Hist.fields.{4aa153e1-86c6-4801-a6cd-e56e2fba2c49}tareaCapturada',null),
'recordType!{c531595c-c3b5-454c-a355-8145e7e27e9a}SCA2 Solicitud.fields.{dd94a46e-c889-419b-ba40-8f8283ef392f}argumentoPositivo':index(fv!item,'recordType!{3af38605-67f3-4f9e-971c-7fd784e69d87}SCA2 Solicitud Hist.fields.{b62b3b72-ad66-49c0-a871-621906d74d99}argumentoPositivo',null),
'recordType!{c531595c-c3b5-454c-a355-8145e7e27e9a}SCA2 Solicitud.fields.{46dfef27-b99b-495b-b839-e9fa869c3b8e}isPolizaPrra':index(fv!item,'recordType!{3af38605-67f3-4f9e-971c-7fd784e69d87}SCA2 Solicitud Hist.fields.{09d8a927-bc4e-4793-a8ed-450dbf7a24db}isPolizaPrra',null),
'recordType!{c531595c-c3b5-454c-a355-8145e7e27e9a}SCA2 Solicitud.fields.{ae9c1bac-069e-40a4-a0c0-0bc0d805892a}dueEnviado':index(fv!item,'recordType!{3af38605-67f3-4f9e-971c-7fd784e69d87}SCA2 Solicitud Hist.fields.{27d1d581-78b3-4ce4-a6e2-e2bf77cfeec8}dueEnviado',null),
'recordType!{c531595c-c3b5-454c-a355-8145e7e27e9a}SCA2 Solicitud.fields.{84d0c156-6f5c-4b94-a489-36d1c9394c38}transactionId':index(fv!item,'recordType!{3af38605-67f3-4f9e-971c-7fd784e69d87}SCA2 Solicitud Hist.fields.{105db679-d8cb-46da-bbd4-83dd1599c988}transactionId',null),
'recordType!{c531595c-c3b5-454c-a355-8145e7e27e9a}SCA2 Solicitud.fields.{425684ff-66e8-4c2a-a9dd-254a071d3ecd}grupoAsignacion':index(fv!item,'recordType!{3af38605-67f3-4f9e-971c-7fd784e69d87}SCA2 Solicitud Hist.fields.{c4fefe4d-d35b-429e-83e6-0596f6135375}grupoAsignacion',null),
'recordType!{c531595c-c3b5-454c-a355-8145e7e27e9a}SCA2 Solicitud.fields.{5d15e326-5905-49b6-a9f4-6e140c09d133}canal':index(fv!item,'recordType!{3af38605-67f3-4f9e-971c-7fd784e69d87}SCA2 Solicitud Hist.fields.{0c691a08-c072-4b58-a143-8317d56bb792}canal',null),
'recordType!{c531595c-c3b5-454c-a355-8145e7e27e9a}SCA2 Solicitud.fields.{8b32dc7a-4e4d-47e5-8903-59604b977405}idioma':index(fv!item,'recordType!{3af38605-67f3-4f9e-971c-7fd784e69d87}SCA2 Solicitud Hist.fields.{ca873221-119d-46b1-a3fd-071fa7e48280}idioma',null),
'recordType!{c531595c-c3b5-454c-a355-8145e7e27e9a}SCA2 Solicitud.fields.{be986745-0506-47e0-b66b-5cefbec9c442}idNegocio':index(fv!item,'recordType!{3af38605-67f3-4f9e-971c-7fd784e69d87}SCA2 Solicitud Hist.fields.{5aedbd61-65f8-4984-b148-ae278ec72e49}idNegocio',null),
'recordType!{c531595c-c3b5-454c-a355-8145e7e27e9a}SCA2 Solicitud.fields.{d6ef36c6-9cde-420b-b5b0-ee475bede827}rol':index(fv!item,'recordType!{3af38605-67f3-4f9e-971c-7fd784e69d87}SCA2 Solicitud Hist.fields.{35343d93-226f-4824-ba68-d74fdb65708a}rol',null),
'recordType!{c531595c-c3b5-454c-a355-8145e7e27e9a}SCA2 Solicitud.fields.{ed8367f4-e16c-41fc-88c3-da2cc19d6ef6}usuario':index(fv!item,'recordType!{3af38605-67f3-4f9e-971c-7fd784e69d87}SCA2 Solicitud Hist.fields.{0268c5ff-8ff1-4b52-9e07-0bd573b57bda}usuario',null),
'recordType!{c531595c-c3b5-454c-a355-8145e7e27e9a}SCA2 Solicitud.fields.{9d6f5168-2056-4295-957e-68ad26d6a2b9}origenPoliza':index(fv!item,'recordType!{3af38605-67f3-4f9e-971c-7fd784e69d87}SCA2 Solicitud Hist.fields.{e34b7809-e66a-4534-88e6-db2baa4abff9}origenPoliza',null),
'recordType!{c531595c-c3b5-454c-a355-8145e7e27e9a}SCA2 Solicitud.fields.{2242a3b0-3166-45d7-91fc-3082f21a1a34}lineaNegocio':index(fv!item,'recordType!{3af38605-67f3-4f9e-971c-7fd784e69d87}SCA2 Solicitud Hist.fields.{23a23967-1c4c-41d7-92aa-90f8d47d23d6}lineaNegocio',null),
'recordType!{c531595c-c3b5-454c-a355-8145e7e27e9a}SCA2 Solicitud.fields.{d32d5c9b-a039-4d69-806b-fee81ce5efa3}version':index(fv!item,'recordType!{3af38605-67f3-4f9e-971c-7fd784e69d87}SCA2 Solicitud Hist.fields.{f1e14a47-e5e5-4a43-80c7-7c87e25378ce}version',null),
'recordType!{c531595c-c3b5-454c-a355-8145e7e27e9a}SCA2 Solicitud.fields.{9bb58055-b089-4aa6-8943-b78a208d1b73}bloqueadoPor':index(fv!item,'recordType!{3af38605-67f3-4f9e-971c-7fd784e69d87}SCA2 Solicitud Hist.fields.{06f5e151-0521-4541-bda1-07081254bba2}bloqueadoPor',null),
'recordType!{c531595c-c3b5-454c-a355-8145e7e27e9a}SCA2 Solicitud.fields.{129dd70b-a733-40f0-ba25-da46ddf454af}bloqueadoHasta':index(fv!item,'recordType!{3af38605-67f3-4f9e-971c-7fd784e69d87}SCA2 Solicitud Hist.fields.{8de50f7e-2408-49ce-a0f3-3f5e2ed52fa2}bloqueadoHasta',null),
'recordType!{c531595c-c3b5-454c-a355-8145e7e27e9a}SCA2 Solicitud.fields.{2d136e05-3f57-41af-8032-6bc068152d14}createdBy':index(fv!item,'recordType!{3af38605-67f3-4f9e-971c-7fd784e69d87}SCA2 Solicitud Hist.fields.{a2caafc3-fdfe-422b-98f1-12e886dab901}createdBy',null),
'recordType!{c531595c-c3b5-454c-a355-8145e7e27e9a}SCA2 Solicitud.fields.{331a1fda-174e-4caf-976e-0e259856800f}createdAt':index(fv!item,'recordType!{3af38605-67f3-4f9e-971c-7fd784e69d87}SCA2 Solicitud Hist.fields.{d3f3bd95-d18d-49f6-bcaf-766f13109058}createdAt',null),
'recordType!{c531595c-c3b5-454c-a355-8145e7e27e9a}SCA2 Solicitud.fields.{41c5ec10-c74b-4893-8e96-ea45a27ec75b}modifiedBy':index(fv!item,'recordType!{3af38605-67f3-4f9e-971c-7fd784e69d87}SCA2 Solicitud Hist.fields.{e18faf83-7edb-4c2b-9780-a0f32f6262de}modifiedBy',null),
'recordType!{c531595c-c3b5-454c-a355-8145e7e27e9a}SCA2 Solicitud.fields.{022e0915-97a9-4742-b07f-1361765eee72}modifiedAt':index(fv!item,'recordType!{3af38605-67f3-4f9e-971c-7fd784e69d87}SCA2 Solicitud Hist.fields.{b566ab6b-ffb0-4804-b65a-d978ad2eec45}modifiedAt',null))))), a!queryRecordType(
                recordType: 'recordType!{c531595c-c3b5-454c-a355-8145e7e27e9a}SCA2 Solicitud',
                filters: a!queryLogicalExpression(
                  operator: "AND",
                  filters: {
                    a!queryFilter(
                      field: 'recordType!{c531595c-c3b5-454c-a355-8145e7e27e9a}SCA2 Solicitud.fields.{f2b6f90b-183b-493e-81c1-d1dd65a6cbd9}idSolicitud',
                      operator: "=",
                      value: ri!idSolicitud
                    )
                  }
                ),
                fields: {
                  'recordType!{c531595c-c3b5-454c-a355-8145e7e27e9a}SCA2 Solicitud.fields.{074b8e94-466e-4e45-8fed-074610396bed}procesoActivo'
                },
                pagingInfo: a!pagingInfo(startIndex: 1, batchSize: 1),
                fetchTotalCount: false
              )),
              "data",
              {}
            ),
            1,
            null
          ),
          'recordType!{c531595c-c3b5-454c-a355-8145e7e27e9a}SCA2 Solicitud.fields.{074b8e94-466e-4e45-8fed-074610396bed}procesoActivo',
          null
        )
      )
    ),
    refreshOnVarChange: { ri!idSolicitud, local!hecho, local!comprobarAhora },
    refreshInterval: if(local!hecho, cons!SCA2_VAL_ESPERA_DECISION_SONDEO_SEGUNDOS / 60, null)
  ),
  local!anulacionEnviada: and(
    local!pantallaActual = "MECANIZACION",
    tostring(local!procesoActivoSol) = "ANL"
  ),
  /* Estado de la solicitud sondeado tras completar: la decisión posterior puede acabar sin tarea MECANIZAR (NO MECANIZAR → cambio de nivel / FIN PROCESO), paridad SCA_Particion */
  local!estadoSolPoll: a!refreshVariable(
    value: if(
      or(
        not(local!hecho),
        a!isNullOrEmpty(ri!idSolicitud)
      ),
      null,
      tostring(
        index(
          index(
            index(
              if(local!esHistPiloto, a!localVariables(local!historicoPiloto:a!queryRecordType(
                recordType: 'recordType!{3af38605-67f3-4f9e-971c-7fd784e69d87}SCA2 Solicitud Hist',
                filters: a!queryLogicalExpression(
                  operator: "AND",
                  filters: {
                    a!queryFilter(
                      field: 'recordType!{3af38605-67f3-4f9e-971c-7fd784e69d87}SCA2 Solicitud Hist.fields.{d60c2f2e-2350-449b-9e99-6cf1f99d416a}idSolicitud',
                      operator: "=",
                      value: ri!idSolicitud
                    )
                  }
                ),
                fields: {
                  'recordType!{3af38605-67f3-4f9e-971c-7fd784e69d87}SCA2 Solicitud Hist.fields.{47bee02b-c64d-4853-ba1e-6e8b094283f8}estadoSolicitud'
                },
                pagingInfo: a!pagingInfo(startIndex: 1, batchSize: 1),
                fetchTotalCount: false
              ), a!update(local!historicoPiloto, "data", a!forEach(items:local!historicoPiloto.data, expression:'recordType!{c531595c-c3b5-454c-a355-8145e7e27e9a}SCA2 Solicitud'('recordType!{c531595c-c3b5-454c-a355-8145e7e27e9a}SCA2 Solicitud.fields.{11313fc1-239e-4e39-9a00-d8494bcd63c2}id':index(fv!item,'recordType!{3af38605-67f3-4f9e-971c-7fd784e69d87}SCA2 Solicitud Hist.fields.{9920c5fb-b429-4b80-9269-f72bdaee1ea8}id',null),
'recordType!{c531595c-c3b5-454c-a355-8145e7e27e9a}SCA2 Solicitud.fields.{f2b6f90b-183b-493e-81c1-d1dd65a6cbd9}idSolicitud':index(fv!item,'recordType!{3af38605-67f3-4f9e-971c-7fd784e69d87}SCA2 Solicitud Hist.fields.{d60c2f2e-2350-449b-9e99-6cf1f99d416a}idSolicitud',null),
'recordType!{c531595c-c3b5-454c-a355-8145e7e27e9a}SCA2 Solicitud.fields.{ea9a37fd-f033-4f83-ad3d-55d6d4a8ae7b}numPoliza':index(fv!item,'recordType!{3af38605-67f3-4f9e-971c-7fd784e69d87}SCA2 Solicitud Hist.fields.{26319114-e070-4ce3-83ee-95dfb6fbab5b}numPoliza',null),
'recordType!{c531595c-c3b5-454c-a355-8145e7e27e9a}SCA2 Solicitud.fields.{65f4378b-cf90-4761-b1d0-16ace177a82c}estadoSolicitud':index(fv!item,'recordType!{3af38605-67f3-4f9e-971c-7fd784e69d87}SCA2 Solicitud Hist.fields.{47bee02b-c64d-4853-ba1e-6e8b094283f8}estadoSolicitud',null),
'recordType!{c531595c-c3b5-454c-a355-8145e7e27e9a}SCA2 Solicitud.fields.{b32247b9-b752-4358-8764-f21df479a82a}interfazActiva':index(fv!item,'recordType!{3af38605-67f3-4f9e-971c-7fd784e69d87}SCA2 Solicitud Hist.fields.{3aa9d6df-4b99-4037-824b-453b37779f73}interfazActiva',null),
'recordType!{c531595c-c3b5-454c-a355-8145e7e27e9a}SCA2 Solicitud.fields.{074b8e94-466e-4e45-8fed-074610396bed}procesoActivo':index(fv!item,'recordType!{3af38605-67f3-4f9e-971c-7fd784e69d87}SCA2 Solicitud Hist.fields.{4272a33f-e815-4248-9cff-88b36ccc2ea6}procesoActivo',null),
'recordType!{c531595c-c3b5-454c-a355-8145e7e27e9a}SCA2 Solicitud.fields.{aeee7621-eaba-483d-b87c-e32730176d31}estadoTarea':index(fv!item,'recordType!{3af38605-67f3-4f9e-971c-7fd784e69d87}SCA2 Solicitud Hist.fields.{ad8b316f-6bb8-45d1-b141-b824d55a1964}estadoTarea',null),
'recordType!{c531595c-c3b5-454c-a355-8145e7e27e9a}SCA2 Solicitud.fields.{3f50e032-f5da-44d7-837c-29ed11f7064b}nodoRelanzar':index(fv!item,'recordType!{3af38605-67f3-4f9e-971c-7fd784e69d87}SCA2 Solicitud Hist.fields.{3e450a77-bdae-4c3d-b2c8-b59969e27c55}nodoRelanzar',null),
'recordType!{c531595c-c3b5-454c-a355-8145e7e27e9a}SCA2 Solicitud.fields.{fad83e30-ced2-4e14-8f03-0c240ead306c}error':index(fv!item,'recordType!{3af38605-67f3-4f9e-971c-7fd784e69d87}SCA2 Solicitud Hist.fields.{c3bd2dcf-af16-4d57-8b46-143491e67744}error',null),
'recordType!{c531595c-c3b5-454c-a355-8145e7e27e9a}SCA2 Solicitud.fields.{dc8d61d0-c1b8-49db-bba2-56d335cb89c5}prioridadTarea':index(fv!item,'recordType!{3af38605-67f3-4f9e-971c-7fd784e69d87}SCA2 Solicitud Hist.fields.{a541d665-be6e-48d0-af04-fbec5ccd594c}prioridadTarea',null),
'recordType!{c531595c-c3b5-454c-a355-8145e7e27e9a}SCA2 Solicitud.fields.{d7ef3591-6cc4-4094-9ebf-878665a93660}caducidadTarea':index(fv!item,'recordType!{3af38605-67f3-4f9e-971c-7fd784e69d87}SCA2 Solicitud Hist.fields.{fd844a43-02f0-4927-81b7-d1dc8dbbe8a8}caducidadTarea',null),
'recordType!{c531595c-c3b5-454c-a355-8145e7e27e9a}SCA2 Solicitud.fields.{6da95481-fa80-4768-9b86-2fae6259874e}nivelIntervencion':index(fv!item,'recordType!{3af38605-67f3-4f9e-971c-7fd784e69d87}SCA2 Solicitud Hist.fields.{2127cbed-7bdd-45d1-a9df-d8570d6949ae}nivelIntervencion',null),
'recordType!{c531595c-c3b5-454c-a355-8145e7e27e9a}SCA2 Solicitud.fields.{6117c6fa-c350-4877-b742-f11225ec3df0}fecInicioNivel':index(fv!item,'recordType!{3af38605-67f3-4f9e-971c-7fd784e69d87}SCA2 Solicitud Hist.fields.{8a94f4ab-7689-455e-9449-8348eee8bd6c}fecInicioNivel',null),
'recordType!{c531595c-c3b5-454c-a355-8145e7e27e9a}SCA2 Solicitud.fields.{138ed76e-bc1d-498e-a638-acef5440d937}fechaDietario':index(fv!item,'recordType!{3af38605-67f3-4f9e-971c-7fd784e69d87}SCA2 Solicitud Hist.fields.{ba60476c-81bd-426a-bb42-82610ee7d720}fechaDietario',null),
'recordType!{c531595c-c3b5-454c-a355-8145e7e27e9a}SCA2 Solicitud.fields.{db73fd3a-313e-428b-8c9a-7162787fc996}contadorPosponer':index(fv!item,'recordType!{3af38605-67f3-4f9e-971c-7fd784e69d87}SCA2 Solicitud Hist.fields.{860dfa47-82b8-4c6a-afc6-75f6e71017c3}contadorPosponer',null),
'recordType!{c531595c-c3b5-454c-a355-8145e7e27e9a}SCA2 Solicitud.fields.{0dd20f14-e41a-423d-b5a1-9901b88e2287}mecanizacionRealizada':index(fv!item,'recordType!{3af38605-67f3-4f9e-971c-7fd784e69d87}SCA2 Solicitud Hist.fields.{726b4f98-77ee-40ea-a3b9-4b1207d90603}mecanizacionRealizada',null),
'recordType!{c531595c-c3b5-454c-a355-8145e7e27e9a}SCA2 Solicitud.fields.{fb0a7dae-495d-49c1-b040-ddf38394fa60}tareaCapturada':index(fv!item,'recordType!{3af38605-67f3-4f9e-971c-7fd784e69d87}SCA2 Solicitud Hist.fields.{4aa153e1-86c6-4801-a6cd-e56e2fba2c49}tareaCapturada',null),
'recordType!{c531595c-c3b5-454c-a355-8145e7e27e9a}SCA2 Solicitud.fields.{dd94a46e-c889-419b-ba40-8f8283ef392f}argumentoPositivo':index(fv!item,'recordType!{3af38605-67f3-4f9e-971c-7fd784e69d87}SCA2 Solicitud Hist.fields.{b62b3b72-ad66-49c0-a871-621906d74d99}argumentoPositivo',null),
'recordType!{c531595c-c3b5-454c-a355-8145e7e27e9a}SCA2 Solicitud.fields.{46dfef27-b99b-495b-b839-e9fa869c3b8e}isPolizaPrra':index(fv!item,'recordType!{3af38605-67f3-4f9e-971c-7fd784e69d87}SCA2 Solicitud Hist.fields.{09d8a927-bc4e-4793-a8ed-450dbf7a24db}isPolizaPrra',null),
'recordType!{c531595c-c3b5-454c-a355-8145e7e27e9a}SCA2 Solicitud.fields.{ae9c1bac-069e-40a4-a0c0-0bc0d805892a}dueEnviado':index(fv!item,'recordType!{3af38605-67f3-4f9e-971c-7fd784e69d87}SCA2 Solicitud Hist.fields.{27d1d581-78b3-4ce4-a6e2-e2bf77cfeec8}dueEnviado',null),
'recordType!{c531595c-c3b5-454c-a355-8145e7e27e9a}SCA2 Solicitud.fields.{84d0c156-6f5c-4b94-a489-36d1c9394c38}transactionId':index(fv!item,'recordType!{3af38605-67f3-4f9e-971c-7fd784e69d87}SCA2 Solicitud Hist.fields.{105db679-d8cb-46da-bbd4-83dd1599c988}transactionId',null),
'recordType!{c531595c-c3b5-454c-a355-8145e7e27e9a}SCA2 Solicitud.fields.{425684ff-66e8-4c2a-a9dd-254a071d3ecd}grupoAsignacion':index(fv!item,'recordType!{3af38605-67f3-4f9e-971c-7fd784e69d87}SCA2 Solicitud Hist.fields.{c4fefe4d-d35b-429e-83e6-0596f6135375}grupoAsignacion',null),
'recordType!{c531595c-c3b5-454c-a355-8145e7e27e9a}SCA2 Solicitud.fields.{5d15e326-5905-49b6-a9f4-6e140c09d133}canal':index(fv!item,'recordType!{3af38605-67f3-4f9e-971c-7fd784e69d87}SCA2 Solicitud Hist.fields.{0c691a08-c072-4b58-a143-8317d56bb792}canal',null),
'recordType!{c531595c-c3b5-454c-a355-8145e7e27e9a}SCA2 Solicitud.fields.{8b32dc7a-4e4d-47e5-8903-59604b977405}idioma':index(fv!item,'recordType!{3af38605-67f3-4f9e-971c-7fd784e69d87}SCA2 Solicitud Hist.fields.{ca873221-119d-46b1-a3fd-071fa7e48280}idioma',null),
'recordType!{c531595c-c3b5-454c-a355-8145e7e27e9a}SCA2 Solicitud.fields.{be986745-0506-47e0-b66b-5cefbec9c442}idNegocio':index(fv!item,'recordType!{3af38605-67f3-4f9e-971c-7fd784e69d87}SCA2 Solicitud Hist.fields.{5aedbd61-65f8-4984-b148-ae278ec72e49}idNegocio',null),
'recordType!{c531595c-c3b5-454c-a355-8145e7e27e9a}SCA2 Solicitud.fields.{d6ef36c6-9cde-420b-b5b0-ee475bede827}rol':index(fv!item,'recordType!{3af38605-67f3-4f9e-971c-7fd784e69d87}SCA2 Solicitud Hist.fields.{35343d93-226f-4824-ba68-d74fdb65708a}rol',null),
'recordType!{c531595c-c3b5-454c-a355-8145e7e27e9a}SCA2 Solicitud.fields.{ed8367f4-e16c-41fc-88c3-da2cc19d6ef6}usuario':index(fv!item,'recordType!{3af38605-67f3-4f9e-971c-7fd784e69d87}SCA2 Solicitud Hist.fields.{0268c5ff-8ff1-4b52-9e07-0bd573b57bda}usuario',null),
'recordType!{c531595c-c3b5-454c-a355-8145e7e27e9a}SCA2 Solicitud.fields.{9d6f5168-2056-4295-957e-68ad26d6a2b9}origenPoliza':index(fv!item,'recordType!{3af38605-67f3-4f9e-971c-7fd784e69d87}SCA2 Solicitud Hist.fields.{e34b7809-e66a-4534-88e6-db2baa4abff9}origenPoliza',null),
'recordType!{c531595c-c3b5-454c-a355-8145e7e27e9a}SCA2 Solicitud.fields.{2242a3b0-3166-45d7-91fc-3082f21a1a34}lineaNegocio':index(fv!item,'recordType!{3af38605-67f3-4f9e-971c-7fd784e69d87}SCA2 Solicitud Hist.fields.{23a23967-1c4c-41d7-92aa-90f8d47d23d6}lineaNegocio',null),
'recordType!{c531595c-c3b5-454c-a355-8145e7e27e9a}SCA2 Solicitud.fields.{d32d5c9b-a039-4d69-806b-fee81ce5efa3}version':index(fv!item,'recordType!{3af38605-67f3-4f9e-971c-7fd784e69d87}SCA2 Solicitud Hist.fields.{f1e14a47-e5e5-4a43-80c7-7c87e25378ce}version',null),
'recordType!{c531595c-c3b5-454c-a355-8145e7e27e9a}SCA2 Solicitud.fields.{9bb58055-b089-4aa6-8943-b78a208d1b73}bloqueadoPor':index(fv!item,'recordType!{3af38605-67f3-4f9e-971c-7fd784e69d87}SCA2 Solicitud Hist.fields.{06f5e151-0521-4541-bda1-07081254bba2}bloqueadoPor',null),
'recordType!{c531595c-c3b5-454c-a355-8145e7e27e9a}SCA2 Solicitud.fields.{129dd70b-a733-40f0-ba25-da46ddf454af}bloqueadoHasta':index(fv!item,'recordType!{3af38605-67f3-4f9e-971c-7fd784e69d87}SCA2 Solicitud Hist.fields.{8de50f7e-2408-49ce-a0f3-3f5e2ed52fa2}bloqueadoHasta',null),
'recordType!{c531595c-c3b5-454c-a355-8145e7e27e9a}SCA2 Solicitud.fields.{2d136e05-3f57-41af-8032-6bc068152d14}createdBy':index(fv!item,'recordType!{3af38605-67f3-4f9e-971c-7fd784e69d87}SCA2 Solicitud Hist.fields.{a2caafc3-fdfe-422b-98f1-12e886dab901}createdBy',null),
'recordType!{c531595c-c3b5-454c-a355-8145e7e27e9a}SCA2 Solicitud.fields.{331a1fda-174e-4caf-976e-0e259856800f}createdAt':index(fv!item,'recordType!{3af38605-67f3-4f9e-971c-7fd784e69d87}SCA2 Solicitud Hist.fields.{d3f3bd95-d18d-49f6-bcaf-766f13109058}createdAt',null),
'recordType!{c531595c-c3b5-454c-a355-8145e7e27e9a}SCA2 Solicitud.fields.{41c5ec10-c74b-4893-8e96-ea45a27ec75b}modifiedBy':index(fv!item,'recordType!{3af38605-67f3-4f9e-971c-7fd784e69d87}SCA2 Solicitud Hist.fields.{e18faf83-7edb-4c2b-9780-a0f32f6262de}modifiedBy',null),
'recordType!{c531595c-c3b5-454c-a355-8145e7e27e9a}SCA2 Solicitud.fields.{022e0915-97a9-4742-b07f-1361765eee72}modifiedAt':index(fv!item,'recordType!{3af38605-67f3-4f9e-971c-7fd784e69d87}SCA2 Solicitud Hist.fields.{b566ab6b-ffb0-4804-b65a-d978ad2eec45}modifiedAt',null))))), a!queryRecordType(
                recordType: 'recordType!{c531595c-c3b5-454c-a355-8145e7e27e9a}SCA2 Solicitud',
                filters: a!queryLogicalExpression(
                  operator: "AND",
                  filters: {
                    a!queryFilter(
                      field: 'recordType!{c531595c-c3b5-454c-a355-8145e7e27e9a}SCA2 Solicitud.fields.{f2b6f90b-183b-493e-81c1-d1dd65a6cbd9}idSolicitud',
                      operator: "=",
                      value: ri!idSolicitud
                    )
                  }
                ),
                fields: {
                  'recordType!{c531595c-c3b5-454c-a355-8145e7e27e9a}SCA2 Solicitud.fields.{65f4378b-cf90-4761-b1d0-16ace177a82c}estadoSolicitud'
                },
                pagingInfo: a!pagingInfo(startIndex: 1, batchSize: 1),
                fetchTotalCount: false
              )),
              "data",
              {}
            ),
            1,
            null
          ),
          'recordType!{c531595c-c3b5-454c-a355-8145e7e27e9a}SCA2 Solicitud.fields.{65f4378b-cf90-4761-b1d0-16ace177a82c}estadoSolicitud',
          null
        )
      )
    ),
    refreshOnVarChange: { ri!idSolicitud, local!hecho, local!comprobarAhora },
    refreshInterval: if(local!hecho, cons!SCA2_VAL_ESPERA_DECISION_SONDEO_SEGUNDOS / 60, null)
  ),
  /* Otra tarea PENDIENTE (distinta de la recién completada): la decisión ha continuado por otra acción/nivel */
  local!tareaPendiente: a!refreshVariable(
    value: if(
      or(
        not(local!hecho),
        a!isNullOrEmpty(ri!idSolicitud),
        local!pantallaActual = "MECANIZACION"
      ),
      null,
      index(
        index(
          if(local!esHistPiloto, a!localVariables(local!historicoPiloto:a!queryRecordType(
            recordType: 'recordType!{236c22e1-f0fb-4186-b235-72c3397b5241}SCA2 Tarea Hist',
            filters: a!queryLogicalExpression(
              operator: "AND",
              filters: {
                a!queryFilter(
                  field: 'recordType!{236c22e1-f0fb-4186-b235-72c3397b5241}SCA2 Tarea Hist.fields.{c266d3ba-4963-4d00-a167-66e46d87b0d0}idSolicitud',
                  operator: "=",
                  value: ri!idSolicitud
                ),
                a!queryFilter(
                  field: 'recordType!{236c22e1-f0fb-4186-b235-72c3397b5241}SCA2 Tarea Hist.fields.{c6049978-a256-4618-9c15-8bf2257c5800}estado',
                  operator: "=",
                  value: cons!SCA2_TXT_ESTADO_TAREA_PENDIENTE
                ),
                a!queryFilter(
                  field: 'recordType!{236c22e1-f0fb-4186-b235-72c3397b5241}SCA2 Tarea Hist.fields.{f824d911-30eb-4329-a43b-3921fa3ab9eb}id',
                  operator: "<>",
                  value: ri!idTareaAccion,
                  applyWhen: a!isNotNullOrEmpty(ri!idTareaAccion)
                ),
                /* R29-A: tras un salto en la misma pantalla (pantallaTras) la tarea recién gestionada es local!idTareaTras; INDUCCION es interna */
                a!queryFilter(
                  field: 'recordType!{236c22e1-f0fb-4186-b235-72c3397b5241}SCA2 Tarea Hist.fields.{f824d911-30eb-4329-a43b-3921fa3ab9eb}id',
                  operator: "<>",
                  value: local!idTareaTras,
                  applyWhen: a!isNotNullOrEmpty(local!idTareaTras)
                ),
                a!queryFilter(
                  field: 'recordType!{236c22e1-f0fb-4186-b235-72c3397b5241}SCA2 Tarea Hist.fields.{12fe3737-04f5-47c9-b4ed-d152ba2e42ee}tipo',
                  operator: "<>",
                  value: "INDUCCION"
                )
              }
            ),
            fields: {
              'recordType!{236c22e1-f0fb-4186-b235-72c3397b5241}SCA2 Tarea Hist.fields.{f824d911-30eb-4329-a43b-3921fa3ab9eb}id',
              'recordType!{236c22e1-f0fb-4186-b235-72c3397b5241}SCA2 Tarea Hist.fields.{cebc2e55-95fc-47d1-b92d-d7cca3b24bc5}nombreTarea',
              'recordType!{236c22e1-f0fb-4186-b235-72c3397b5241}SCA2 Tarea Hist.fields.{12fe3737-04f5-47c9-b4ed-d152ba2e42ee}tipo',
              'recordType!{236c22e1-f0fb-4186-b235-72c3397b5241}SCA2 Tarea Hist.fields.{c6049978-a256-4618-9c15-8bf2257c5800}estado',
              'recordType!{236c22e1-f0fb-4186-b235-72c3397b5241}SCA2 Tarea Hist.fields.{b342574d-bdcb-42e1-9a19-900e2c4ea7d1}asignadoA',
              'recordType!{236c22e1-f0fb-4186-b235-72c3397b5241}SCA2 Tarea Hist.fields.{a8373f21-80cd-4778-a006-dcaf287296ad}grupo'
            },
            pagingInfo: a!pagingInfo(
              startIndex: 1,
              batchSize: 1,
              sort: a!sortInfo(
                field: 'recordType!{236c22e1-f0fb-4186-b235-72c3397b5241}SCA2 Tarea Hist.fields.{f824d911-30eb-4329-a43b-3921fa3ab9eb}id',
                ascending: false
              )
            )
          ), a!update(local!historicoPiloto, "data", a!forEach(items:local!historicoPiloto.data, expression:'recordType!{696285d3-cb21-4f27-adce-66354ebf2b89}SCA2 Tarea'('recordType!{696285d3-cb21-4f27-adce-66354ebf2b89}SCA2 Tarea.fields.{82a6a3b4-5afe-4dd3-a7f3-46f806490910}id':index(fv!item,'recordType!{236c22e1-f0fb-4186-b235-72c3397b5241}SCA2 Tarea Hist.fields.{f824d911-30eb-4329-a43b-3921fa3ab9eb}id',null),
'recordType!{696285d3-cb21-4f27-adce-66354ebf2b89}SCA2 Tarea.fields.{32e5a534-ad1a-4f96-b824-41690f0aba43}idSolicitud':index(fv!item,'recordType!{236c22e1-f0fb-4186-b235-72c3397b5241}SCA2 Tarea Hist.fields.{c266d3ba-4963-4d00-a167-66e46d87b0d0}idSolicitud',null),
'recordType!{696285d3-cb21-4f27-adce-66354ebf2b89}SCA2 Tarea.fields.{dcf12abd-ff89-48aa-955b-9d099c4ff24a}numPoliza':index(fv!item,'recordType!{236c22e1-f0fb-4186-b235-72c3397b5241}SCA2 Tarea Hist.fields.{9a4022b9-c640-4610-a202-6e87f20014e4}numPoliza',null),
'recordType!{696285d3-cb21-4f27-adce-66354ebf2b89}SCA2 Tarea.fields.{892f047d-1737-4a64-9c7e-81e0ff00b563}nombreTarea':index(fv!item,'recordType!{236c22e1-f0fb-4186-b235-72c3397b5241}SCA2 Tarea Hist.fields.{cebc2e55-95fc-47d1-b92d-d7cca3b24bc5}nombreTarea',null),
'recordType!{696285d3-cb21-4f27-adce-66354ebf2b89}SCA2 Tarea.fields.{1a10cef3-4704-407c-8c2d-5ff372a15121}tipo':index(fv!item,'recordType!{236c22e1-f0fb-4186-b235-72c3397b5241}SCA2 Tarea Hist.fields.{12fe3737-04f5-47c9-b4ed-d152ba2e42ee}tipo',null),
'recordType!{696285d3-cb21-4f27-adce-66354ebf2b89}SCA2 Tarea.fields.{e7be363c-399e-48a5-9242-3b2a65680f0f}estado':index(fv!item,'recordType!{236c22e1-f0fb-4186-b235-72c3397b5241}SCA2 Tarea Hist.fields.{c6049978-a256-4618-9c15-8bf2257c5800}estado',null),
'recordType!{696285d3-cb21-4f27-adce-66354ebf2b89}SCA2 Tarea.fields.{b06d9250-9260-4788-87f1-041d09d9ac86}proceso':index(fv!item,'recordType!{236c22e1-f0fb-4186-b235-72c3397b5241}SCA2 Tarea Hist.fields.{5d6e1472-0a0b-4823-ab4f-845caeec94cd}proceso',null),
'recordType!{696285d3-cb21-4f27-adce-66354ebf2b89}SCA2 Tarea.fields.{d030a7c6-ad29-42ee-935f-f2b898834ae7}propietario':index(fv!item,'recordType!{236c22e1-f0fb-4186-b235-72c3397b5241}SCA2 Tarea Hist.fields.{e282162c-75a8-49d3-8275-f65774935c65}propietario',null),
'recordType!{696285d3-cb21-4f27-adce-66354ebf2b89}SCA2 Tarea.fields.{ca504656-ecb9-4d9a-9930-639d875198fb}asignadoA':index(fv!item,'recordType!{236c22e1-f0fb-4186-b235-72c3397b5241}SCA2 Tarea Hist.fields.{b342574d-bdcb-42e1-9a19-900e2c4ea7d1}asignadoA',null),
'recordType!{696285d3-cb21-4f27-adce-66354ebf2b89}SCA2 Tarea.fields.{07a5e61d-e9af-47dd-8e7d-293ce1ff7a00}grupo':index(fv!item,'recordType!{236c22e1-f0fb-4186-b235-72c3397b5241}SCA2 Tarea Hist.fields.{a8373f21-80cd-4778-a006-dcaf287296ad}grupo',null),
'recordType!{696285d3-cb21-4f27-adce-66354ebf2b89}SCA2 Tarea.fields.{1fdfaf95-abc2-47ce-b6bd-651b72d09bef}prioridad':index(fv!item,'recordType!{236c22e1-f0fb-4186-b235-72c3397b5241}SCA2 Tarea Hist.fields.{56245236-8556-43ca-8a9e-c6e80de1b38e}prioridad',null),
'recordType!{696285d3-cb21-4f27-adce-66354ebf2b89}SCA2 Tarea.fields.{b563186d-85c1-43ca-b9ec-74548e606e12}fechaCreacion':index(fv!item,'recordType!{236c22e1-f0fb-4186-b235-72c3397b5241}SCA2 Tarea Hist.fields.{57827ff0-bcbf-4f5d-99f2-1b4934160973}fechaCreacion',null),
'recordType!{696285d3-cb21-4f27-adce-66354ebf2b89}SCA2 Tarea.fields.{9630cc5f-a395-4247-9fa1-5eaf51984c08}fechaCaducidad':index(fv!item,'recordType!{236c22e1-f0fb-4186-b235-72c3397b5241}SCA2 Tarea Hist.fields.{a699907e-5197-4c27-9a3e-f08907edc876}fechaCaducidad',null),
'recordType!{696285d3-cb21-4f27-adce-66354ebf2b89}SCA2 Tarea.fields.{fbf2e73f-38cb-4db5-abf6-50d8b7392118}fechaCaptura':index(fv!item,'recordType!{236c22e1-f0fb-4186-b235-72c3397b5241}SCA2 Tarea Hist.fields.{710a8481-799d-46e4-90f3-2b51023a5837}fechaCaptura',null),
'recordType!{696285d3-cb21-4f27-adce-66354ebf2b89}SCA2 Tarea.fields.{ba1b2a33-3e00-4e18-96bf-d3cfd74f342b}fechaCierre':index(fv!item,'recordType!{236c22e1-f0fb-4186-b235-72c3397b5241}SCA2 Tarea Hist.fields.{137bf403-1043-47c9-97a2-2c6d03075ce2}fechaCierre',null),
'recordType!{696285d3-cb21-4f27-adce-66354ebf2b89}SCA2 Tarea.fields.{c2342291-e07f-457b-9f1b-311b528a9cc6}dueEnviado':index(fv!item,'recordType!{236c22e1-f0fb-4186-b235-72c3397b5241}SCA2 Tarea Hist.fields.{2df7f9f0-c75f-47c0-9779-21eb12981fa2}dueEnviado',null),
'recordType!{696285d3-cb21-4f27-adce-66354ebf2b89}SCA2 Tarea.fields.{90ecf1b6-4da4-477f-923b-d4ad9431fa98}tokenTarea':index(fv!item,'recordType!{236c22e1-f0fb-4186-b235-72c3397b5241}SCA2 Tarea Hist.fields.{831a7011-854f-4a90-8abe-544b7de8145c}tokenTarea',null))))), a!queryRecordType(
            recordType: 'recordType!{696285d3-cb21-4f27-adce-66354ebf2b89}SCA2 Tarea',
            filters: a!queryLogicalExpression(
              operator: "AND",
              filters: {
                a!queryFilter(
                  field: 'recordType!{696285d3-cb21-4f27-adce-66354ebf2b89}SCA2 Tarea.fields.{32e5a534-ad1a-4f96-b824-41690f0aba43}idSolicitud',
                  operator: "=",
                  value: ri!idSolicitud
                ),
                a!queryFilter(
                  field: 'recordType!{696285d3-cb21-4f27-adce-66354ebf2b89}SCA2 Tarea.fields.{e7be363c-399e-48a5-9242-3b2a65680f0f}estado',
                  operator: "=",
                  value: cons!SCA2_TXT_ESTADO_TAREA_PENDIENTE
                ),
                a!queryFilter(
                  field: 'recordType!{696285d3-cb21-4f27-adce-66354ebf2b89}SCA2 Tarea.fields.{82a6a3b4-5afe-4dd3-a7f3-46f806490910}id',
                  operator: "<>",
                  value: ri!idTareaAccion,
                  applyWhen: a!isNotNullOrEmpty(ri!idTareaAccion)
                ),
                /* R29-A: tras un salto en la misma pantalla (pantallaTras) la tarea recién gestionada es local!idTareaTras; INDUCCION es interna */
                a!queryFilter(
                  field: 'recordType!{696285d3-cb21-4f27-adce-66354ebf2b89}SCA2 Tarea.fields.{82a6a3b4-5afe-4dd3-a7f3-46f806490910}id',
                  operator: "<>",
                  value: local!idTareaTras,
                  applyWhen: a!isNotNullOrEmpty(local!idTareaTras)
                ),
                a!queryFilter(
                  field: 'recordType!{696285d3-cb21-4f27-adce-66354ebf2b89}SCA2 Tarea.fields.{1a10cef3-4704-407c-8c2d-5ff372a15121}tipo',
                  operator: "<>",
                  value: "INDUCCION"
                )
              }
            ),
            fields: {
              'recordType!{696285d3-cb21-4f27-adce-66354ebf2b89}SCA2 Tarea.fields.{82a6a3b4-5afe-4dd3-a7f3-46f806490910}id',
              'recordType!{696285d3-cb21-4f27-adce-66354ebf2b89}SCA2 Tarea.fields.{892f047d-1737-4a64-9c7e-81e0ff00b563}nombreTarea',
              'recordType!{696285d3-cb21-4f27-adce-66354ebf2b89}SCA2 Tarea.fields.{1a10cef3-4704-407c-8c2d-5ff372a15121}tipo',
              'recordType!{696285d3-cb21-4f27-adce-66354ebf2b89}SCA2 Tarea.fields.{e7be363c-399e-48a5-9242-3b2a65680f0f}estado',
              'recordType!{696285d3-cb21-4f27-adce-66354ebf2b89}SCA2 Tarea.fields.{ca504656-ecb9-4d9a-9930-639d875198fb}asignadoA',
              'recordType!{696285d3-cb21-4f27-adce-66354ebf2b89}SCA2 Tarea.fields.{07a5e61d-e9af-47dd-8e7d-293ce1ff7a00}grupo'
            },
            pagingInfo: a!pagingInfo(
              startIndex: 1,
              batchSize: 1,
              sort: a!sortInfo(
                field: 'recordType!{696285d3-cb21-4f27-adce-66354ebf2b89}SCA2 Tarea.fields.{82a6a3b4-5afe-4dd3-a7f3-46f806490910}id',
                ascending: false
              )
            )
          )),
          "data",
          {}
        ),
        1,
        null
      )
    ),
    refreshOnVarChange: { local!hecho, local!comprobarAhora },
    refreshInterval: cons!SCA2_VAL_ESPERA_DECISION_SONDEO_SEGUNDOS / 60
  ),
  /* Estado de la tarea recién gestionada: COMPLETADA = decisión en curso; PENDIENTE + transición CMD Posponer posterior = pospuesta; CANCELADA = cancelada */
  local!tareaAccionEstado: a!refreshVariable(
    value: if(
      or(
        not(local!hecho),
        a!isNullOrEmpty(
          a!defaultValue(local!idTareaTras, ri!idTareaAccion)
        )
      ),
      null,
      tostring(
        index(
          index(
            index(
              if(local!esHistPiloto, a!localVariables(local!historicoPiloto:a!queryRecordType(
                recordType: 'recordType!{236c22e1-f0fb-4186-b235-72c3397b5241}SCA2 Tarea Hist',
                filters: a!queryFilter(
                  field: 'recordType!{236c22e1-f0fb-4186-b235-72c3397b5241}SCA2 Tarea Hist.fields.{f824d911-30eb-4329-a43b-3921fa3ab9eb}id',
                  operator: "=",
                  value: a!defaultValue(local!idTareaTras, ri!idTareaAccion)
                ),
                fields: {
                  'recordType!{236c22e1-f0fb-4186-b235-72c3397b5241}SCA2 Tarea Hist.fields.{c6049978-a256-4618-9c15-8bf2257c5800}estado'
                },
                pagingInfo: a!pagingInfo(startIndex: 1, batchSize: 1),
                fetchTotalCount: false
              ), a!update(local!historicoPiloto, "data", a!forEach(items:local!historicoPiloto.data, expression:'recordType!{696285d3-cb21-4f27-adce-66354ebf2b89}SCA2 Tarea'('recordType!{696285d3-cb21-4f27-adce-66354ebf2b89}SCA2 Tarea.fields.{82a6a3b4-5afe-4dd3-a7f3-46f806490910}id':index(fv!item,'recordType!{236c22e1-f0fb-4186-b235-72c3397b5241}SCA2 Tarea Hist.fields.{f824d911-30eb-4329-a43b-3921fa3ab9eb}id',null),
'recordType!{696285d3-cb21-4f27-adce-66354ebf2b89}SCA2 Tarea.fields.{32e5a534-ad1a-4f96-b824-41690f0aba43}idSolicitud':index(fv!item,'recordType!{236c22e1-f0fb-4186-b235-72c3397b5241}SCA2 Tarea Hist.fields.{c266d3ba-4963-4d00-a167-66e46d87b0d0}idSolicitud',null),
'recordType!{696285d3-cb21-4f27-adce-66354ebf2b89}SCA2 Tarea.fields.{dcf12abd-ff89-48aa-955b-9d099c4ff24a}numPoliza':index(fv!item,'recordType!{236c22e1-f0fb-4186-b235-72c3397b5241}SCA2 Tarea Hist.fields.{9a4022b9-c640-4610-a202-6e87f20014e4}numPoliza',null),
'recordType!{696285d3-cb21-4f27-adce-66354ebf2b89}SCA2 Tarea.fields.{892f047d-1737-4a64-9c7e-81e0ff00b563}nombreTarea':index(fv!item,'recordType!{236c22e1-f0fb-4186-b235-72c3397b5241}SCA2 Tarea Hist.fields.{cebc2e55-95fc-47d1-b92d-d7cca3b24bc5}nombreTarea',null),
'recordType!{696285d3-cb21-4f27-adce-66354ebf2b89}SCA2 Tarea.fields.{1a10cef3-4704-407c-8c2d-5ff372a15121}tipo':index(fv!item,'recordType!{236c22e1-f0fb-4186-b235-72c3397b5241}SCA2 Tarea Hist.fields.{12fe3737-04f5-47c9-b4ed-d152ba2e42ee}tipo',null),
'recordType!{696285d3-cb21-4f27-adce-66354ebf2b89}SCA2 Tarea.fields.{e7be363c-399e-48a5-9242-3b2a65680f0f}estado':index(fv!item,'recordType!{236c22e1-f0fb-4186-b235-72c3397b5241}SCA2 Tarea Hist.fields.{c6049978-a256-4618-9c15-8bf2257c5800}estado',null),
'recordType!{696285d3-cb21-4f27-adce-66354ebf2b89}SCA2 Tarea.fields.{b06d9250-9260-4788-87f1-041d09d9ac86}proceso':index(fv!item,'recordType!{236c22e1-f0fb-4186-b235-72c3397b5241}SCA2 Tarea Hist.fields.{5d6e1472-0a0b-4823-ab4f-845caeec94cd}proceso',null),
'recordType!{696285d3-cb21-4f27-adce-66354ebf2b89}SCA2 Tarea.fields.{d030a7c6-ad29-42ee-935f-f2b898834ae7}propietario':index(fv!item,'recordType!{236c22e1-f0fb-4186-b235-72c3397b5241}SCA2 Tarea Hist.fields.{e282162c-75a8-49d3-8275-f65774935c65}propietario',null),
'recordType!{696285d3-cb21-4f27-adce-66354ebf2b89}SCA2 Tarea.fields.{ca504656-ecb9-4d9a-9930-639d875198fb}asignadoA':index(fv!item,'recordType!{236c22e1-f0fb-4186-b235-72c3397b5241}SCA2 Tarea Hist.fields.{b342574d-bdcb-42e1-9a19-900e2c4ea7d1}asignadoA',null),
'recordType!{696285d3-cb21-4f27-adce-66354ebf2b89}SCA2 Tarea.fields.{07a5e61d-e9af-47dd-8e7d-293ce1ff7a00}grupo':index(fv!item,'recordType!{236c22e1-f0fb-4186-b235-72c3397b5241}SCA2 Tarea Hist.fields.{a8373f21-80cd-4778-a006-dcaf287296ad}grupo',null),
'recordType!{696285d3-cb21-4f27-adce-66354ebf2b89}SCA2 Tarea.fields.{1fdfaf95-abc2-47ce-b6bd-651b72d09bef}prioridad':index(fv!item,'recordType!{236c22e1-f0fb-4186-b235-72c3397b5241}SCA2 Tarea Hist.fields.{56245236-8556-43ca-8a9e-c6e80de1b38e}prioridad',null),
'recordType!{696285d3-cb21-4f27-adce-66354ebf2b89}SCA2 Tarea.fields.{b563186d-85c1-43ca-b9ec-74548e606e12}fechaCreacion':index(fv!item,'recordType!{236c22e1-f0fb-4186-b235-72c3397b5241}SCA2 Tarea Hist.fields.{57827ff0-bcbf-4f5d-99f2-1b4934160973}fechaCreacion',null),
'recordType!{696285d3-cb21-4f27-adce-66354ebf2b89}SCA2 Tarea.fields.{9630cc5f-a395-4247-9fa1-5eaf51984c08}fechaCaducidad':index(fv!item,'recordType!{236c22e1-f0fb-4186-b235-72c3397b5241}SCA2 Tarea Hist.fields.{a699907e-5197-4c27-9a3e-f08907edc876}fechaCaducidad',null),
'recordType!{696285d3-cb21-4f27-adce-66354ebf2b89}SCA2 Tarea.fields.{fbf2e73f-38cb-4db5-abf6-50d8b7392118}fechaCaptura':index(fv!item,'recordType!{236c22e1-f0fb-4186-b235-72c3397b5241}SCA2 Tarea Hist.fields.{710a8481-799d-46e4-90f3-2b51023a5837}fechaCaptura',null),
'recordType!{696285d3-cb21-4f27-adce-66354ebf2b89}SCA2 Tarea.fields.{ba1b2a33-3e00-4e18-96bf-d3cfd74f342b}fechaCierre':index(fv!item,'recordType!{236c22e1-f0fb-4186-b235-72c3397b5241}SCA2 Tarea Hist.fields.{137bf403-1043-47c9-97a2-2c6d03075ce2}fechaCierre',null),
'recordType!{696285d3-cb21-4f27-adce-66354ebf2b89}SCA2 Tarea.fields.{c2342291-e07f-457b-9f1b-311b528a9cc6}dueEnviado':index(fv!item,'recordType!{236c22e1-f0fb-4186-b235-72c3397b5241}SCA2 Tarea Hist.fields.{2df7f9f0-c75f-47c0-9779-21eb12981fa2}dueEnviado',null),
'recordType!{696285d3-cb21-4f27-adce-66354ebf2b89}SCA2 Tarea.fields.{90ecf1b6-4da4-477f-923b-d4ad9431fa98}tokenTarea':index(fv!item,'recordType!{236c22e1-f0fb-4186-b235-72c3397b5241}SCA2 Tarea Hist.fields.{831a7011-854f-4a90-8abe-544b7de8145c}tokenTarea',null))))), a!queryRecordType(
                recordType: 'recordType!{696285d3-cb21-4f27-adce-66354ebf2b89}SCA2 Tarea',
                filters: a!queryFilter(
                  field: 'recordType!{696285d3-cb21-4f27-adce-66354ebf2b89}SCA2 Tarea.fields.{82a6a3b4-5afe-4dd3-a7f3-46f806490910}id',
                  operator: "=",
                  value: a!defaultValue(local!idTareaTras, ri!idTareaAccion)
                ),
                fields: {
                  'recordType!{696285d3-cb21-4f27-adce-66354ebf2b89}SCA2 Tarea.fields.{e7be363c-399e-48a5-9242-3b2a65680f0f}estado'
                },
                pagingInfo: a!pagingInfo(startIndex: 1, batchSize: 1),
                fetchTotalCount: false
              )),
              "data",
              {}
            ),
            1,
            null
          ),
          'recordType!{696285d3-cb21-4f27-adce-66354ebf2b89}SCA2 Tarea.fields.{e7be363c-399e-48a5-9242-3b2a65680f0f}estado',
          null
        )
      )
    ),
    refreshOnVarChange: {
      ri!idTareaAccion,
      local!idTareaTras,
      local!hecho,
      local!comprobarAhora
    },
    refreshInterval: if(local!hecho, cons!SCA2_VAL_ESPERA_DECISION_SONDEO_SEGUNDOS / 60, null)
  ),
  /* Última transición registrada: tras POSPONER (CMD Posponer) no hay decisión posterior que esperar */
  local!ultimaTransicion: a!refreshVariable(
    value: if(
      or(
        not(local!hecho),
        a!isNullOrEmpty(ri!idSolicitud)
      ),
      null,
      index(
        index(
          if(local!esHistPiloto, a!localVariables(local!historicoPiloto:a!queryRecordType(
            recordType: 'recordType!{bebd74f4-f1b6-46a2-9a3a-54bab1ab9a28}SCA2 Transicion Hist',
            filters: a!queryFilter(
              field: 'recordType!{bebd74f4-f1b6-46a2-9a3a-54bab1ab9a28}SCA2 Transicion Hist.fields.{ae295eea-fecc-4ce6-8206-3607181c8c18}idSolicitud',
              operator: "=",
              value: ri!idSolicitud
            ),
            fields: {
              'recordType!{bebd74f4-f1b6-46a2-9a3a-54bab1ab9a28}SCA2 Transicion Hist.fields.{15375ed4-9c56-407d-858a-d43295230e5e}comando',
              'recordType!{bebd74f4-f1b6-46a2-9a3a-54bab1ab9a28}SCA2 Transicion Hist.fields.{eeaee53d-5857-4e8c-aa59-9f4f8bd524e6}fecha'
            },
            pagingInfo: a!pagingInfo(
              startIndex: 1,
              batchSize: 1,
              sort: a!sortInfo(
                field: 'recordType!{bebd74f4-f1b6-46a2-9a3a-54bab1ab9a28}SCA2 Transicion Hist.fields.{eeaee53d-5857-4e8c-aa59-9f4f8bd524e6}fecha',
                ascending: false
              )
            ),
            fetchTotalCount: false
          ), a!update(local!historicoPiloto, "data", a!forEach(items:local!historicoPiloto.data, expression:'recordType!{0b46024c-58b4-48be-a2a4-20d54bc40815}SCA2 Transicion'('recordType!{0b46024c-58b4-48be-a2a4-20d54bc40815}SCA2 Transicion.fields.{a4991d4a-1b0a-478c-b5ed-a406b2c4ec49}id':index(fv!item,'recordType!{bebd74f4-f1b6-46a2-9a3a-54bab1ab9a28}SCA2 Transicion Hist.fields.{12b77174-16aa-41bd-83f4-c6a2f5a16de8}id',null),
'recordType!{0b46024c-58b4-48be-a2a4-20d54bc40815}SCA2 Transicion.fields.{b2f33c59-6234-472c-b7ec-5065bbdc20fd}idSolicitud':index(fv!item,'recordType!{bebd74f4-f1b6-46a2-9a3a-54bab1ab9a28}SCA2 Transicion Hist.fields.{ae295eea-fecc-4ce6-8206-3607181c8c18}idSolicitud',null),
'recordType!{0b46024c-58b4-48be-a2a4-20d54bc40815}SCA2 Transicion.fields.{cb874e4d-61fb-4bd1-8062-e138a364eb82}comando':index(fv!item,'recordType!{bebd74f4-f1b6-46a2-9a3a-54bab1ab9a28}SCA2 Transicion Hist.fields.{15375ed4-9c56-407d-858a-d43295230e5e}comando',null),
'recordType!{0b46024c-58b4-48be-a2a4-20d54bc40815}SCA2 Transicion.fields.{da4a8a6f-4328-4c24-a224-11e161e714fd}estadoOrigen':index(fv!item,'recordType!{bebd74f4-f1b6-46a2-9a3a-54bab1ab9a28}SCA2 Transicion Hist.fields.{ca92f66c-2269-4bc2-b713-d82f69715c2c}estadoOrigen',null),
'recordType!{0b46024c-58b4-48be-a2a4-20d54bc40815}SCA2 Transicion.fields.{d90be983-e71a-4e50-9d1c-47ef9409f016}estadoDestino':index(fv!item,'recordType!{bebd74f4-f1b6-46a2-9a3a-54bab1ab9a28}SCA2 Transicion Hist.fields.{83b50bf9-3a01-4d32-8519-ef33dfebc7f1}estadoDestino',null),
'recordType!{0b46024c-58b4-48be-a2a4-20d54bc40815}SCA2 Transicion.fields.{7d88ecb4-e44a-4769-9406-e6f929dde5e1}claveIdempotencia':index(fv!item,'recordType!{bebd74f4-f1b6-46a2-9a3a-54bab1ab9a28}SCA2 Transicion Hist.fields.{17927335-2035-4d71-bde8-eb992f6906c0}claveIdempotencia',null),
'recordType!{0b46024c-58b4-48be-a2a4-20d54bc40815}SCA2 Transicion.fields.{afb1bd95-e12a-4919-a15d-9a414a6857cd}resultado':index(fv!item,'recordType!{bebd74f4-f1b6-46a2-9a3a-54bab1ab9a28}SCA2 Transicion Hist.fields.{f365f932-0864-4d47-9e2a-012678fbd7d0}resultado',null),
'recordType!{0b46024c-58b4-48be-a2a4-20d54bc40815}SCA2 Transicion.fields.{c5a7d996-9a79-4c92-afa2-7930f4d967c1}detalle':index(fv!item,'recordType!{bebd74f4-f1b6-46a2-9a3a-54bab1ab9a28}SCA2 Transicion Hist.fields.{fbfb6936-6b9f-4012-9964-ff4af8d2dc81}detalle',null),
'recordType!{0b46024c-58b4-48be-a2a4-20d54bc40815}SCA2 Transicion.fields.{70b2d971-7693-40aa-b447-d8b7898f2c3e}processId':index(fv!item,'recordType!{bebd74f4-f1b6-46a2-9a3a-54bab1ab9a28}SCA2 Transicion Hist.fields.{32a9559e-bf74-4dea-bbb7-a2cb3229dfac}processId',null),
'recordType!{0b46024c-58b4-48be-a2a4-20d54bc40815}SCA2 Transicion.fields.{0b577c50-0666-4463-9ef5-2685e450e1f4}usuario':index(fv!item,'recordType!{bebd74f4-f1b6-46a2-9a3a-54bab1ab9a28}SCA2 Transicion Hist.fields.{11da3ef9-4bc3-43e7-b2f4-608311dc61a4}usuario',null),
'recordType!{0b46024c-58b4-48be-a2a4-20d54bc40815}SCA2 Transicion.fields.{430f97d9-9430-4dab-86e6-4ac327b05db1}fecha':index(fv!item,'recordType!{bebd74f4-f1b6-46a2-9a3a-54bab1ab9a28}SCA2 Transicion Hist.fields.{eeaee53d-5857-4e8c-aa59-9f4f8bd524e6}fecha',null),
'recordType!{0b46024c-58b4-48be-a2a4-20d54bc40815}SCA2 Transicion.fields.{6d4684e9-86b1-48c7-a8ce-8a960d2e6509}duracionMs':index(fv!item,'recordType!{bebd74f4-f1b6-46a2-9a3a-54bab1ab9a28}SCA2 Transicion Hist.fields.{71b26283-b1be-4b68-b96f-576480d14e0c}duracionMs',null))))), a!queryRecordType(
            recordType: 'recordType!{0b46024c-58b4-48be-a2a4-20d54bc40815}SCA2 Transicion',
            filters: a!queryFilter(
              field: 'recordType!{0b46024c-58b4-48be-a2a4-20d54bc40815}SCA2 Transicion.fields.{b2f33c59-6234-472c-b7ec-5065bbdc20fd}idSolicitud',
              operator: "=",
              value: ri!idSolicitud
            ),
            fields: {
              'recordType!{0b46024c-58b4-48be-a2a4-20d54bc40815}SCA2 Transicion.fields.{cb874e4d-61fb-4bd1-8062-e138a364eb82}comando',
              'recordType!{0b46024c-58b4-48be-a2a4-20d54bc40815}SCA2 Transicion.fields.{430f97d9-9430-4dab-86e6-4ac327b05db1}fecha'
            },
            pagingInfo: a!pagingInfo(
              startIndex: 1,
              batchSize: 1,
              sort: a!sortInfo(
                field: 'recordType!{0b46024c-58b4-48be-a2a4-20d54bc40815}SCA2 Transicion.fields.{430f97d9-9430-4dab-86e6-4ac327b05db1}fecha',
                ascending: false
              )
            ),
            fetchTotalCount: false
          )),
          "data",
          {}
        ),
        1,
        null
      )
    ),
    refreshOnVarChange: { ri!idSolicitud, local!hecho, local!comprobarAhora },
    refreshInterval: if(local!hecho, cons!SCA2_VAL_ESPERA_DECISION_SONDEO_SEGUNDOS / 60, null)
  ),
  local!accionCerrada: a!defaultValue(local!tareaAccionEstado, "") = cons!SCA2_TXT_ESTADO_TAREA_COMPLETADA,
  local!tsHecho: a!refreshVariable(
    value: now(),
    refreshOnVarChange: local!hecho
  ),
  local!accionPospuesta: and(
    local!hecho,
    a!isNotNullOrEmpty(local!ultimaTransicion),
    left(
      upper(
        tostring(
          index(
            local!ultimaTransicion,
            'recordType!{0b46024c-58b4-48be-a2a4-20d54bc40815}SCA2 Transicion.fields.{cb874e4d-61fb-4bd1-8062-e138a364eb82}comando',
            ""
          )
        )
      ),
      17
    ) = "SCA2 CMD POSPONER",
    a!defaultValue(
      index(
        local!ultimaTransicion,
        'recordType!{0b46024c-58b4-48be-a2a4-20d54bc40815}SCA2 Transicion.fields.{430f97d9-9430-4dab-86e6-4ac327b05db1}fecha',
        null
      ),
      local!tsHecho - intervalds(0, 0, 1)
    ) >= local!tsHecho - intervalds(0, 1, 0)
  ),
  local!ahora: a!refreshVariable(value: now(), refreshOnVarChange: local!comprobarAhora, refreshInterval: cons!SCA2_VAL_ESPERA_DECISION_SONDEO_SEGUNDOS / 60),
  local!esperaAgotada: and(
    local!hecho,
    local!ahora > a!addDateTime(startDateTime: local!tsHecho, seconds: cons!SCA2_VAL_ESPERA_AGOTADA_SEGUNDOS)
  ),
  local!accionEnCurso: and(
    local!hecho,
    local!pantallaActual <> "MECANIZACION",
    not(local!accionCerrada),
    not(local!accionPospuesta),
    a!defaultValue(local!tareaAccionEstado, cons!SCA2_TXT_ESTADO_TAREA_PENDIENTE) = cons!SCA2_TXT_ESTADO_TAREA_PENDIENTE,
    not(local!esperaAgotada)
  ),
  /* Paridad SCA (SCA_GenerarSolicitudPopup "Se va a redirigir a la anulación."): tras completar, si el motor ha creado una tarea MECANIZAR pendiente, ACEPTAR la abre */
  local!tareaMecanizar: a!refreshVariable(
    value: if(
      or(
        not(local!hecho),
        a!isNullOrEmpty(ri!idSolicitud),
        local!pantallaActual = "MECANIZACION"
      ),
      null,
      index(
        index(
          if(local!esHistPiloto, a!localVariables(local!historicoPiloto:a!queryRecordType(
            recordType: 'recordType!{236c22e1-f0fb-4186-b235-72c3397b5241}SCA2 Tarea Hist',
            filters: a!queryLogicalExpression(
              operator: "AND",
              filters: {
                a!queryFilter(
                  field: 'recordType!{236c22e1-f0fb-4186-b235-72c3397b5241}SCA2 Tarea Hist.fields.{c266d3ba-4963-4d00-a167-66e46d87b0d0}idSolicitud',
                  operator: "=",
                  value: ri!idSolicitud
                ),
                a!queryFilter(
                  field: 'recordType!{236c22e1-f0fb-4186-b235-72c3397b5241}SCA2 Tarea Hist.fields.{c6049978-a256-4618-9c15-8bf2257c5800}estado',
                  operator: "=",
                  value: cons!SCA2_TXT_ESTADO_TAREA_PENDIENTE
                ),
                a!queryFilter(
                  field: 'recordType!{236c22e1-f0fb-4186-b235-72c3397b5241}SCA2 Tarea Hist.fields.{12fe3737-04f5-47c9-b4ed-d152ba2e42ee}tipo',
                  operator: "starts with",
                  value: cons!SCA2_TXT_ACCION_MECANIZAR
                )
              }
            ),
            pagingInfo: a!pagingInfo(
              startIndex: 1,
              batchSize: 1,
              sort: a!sortInfo(
                field: 'recordType!{236c22e1-f0fb-4186-b235-72c3397b5241}SCA2 Tarea Hist.fields.{f824d911-30eb-4329-a43b-3921fa3ab9eb}id',
                ascending: false
              )
            )
          ), a!update(local!historicoPiloto, "data", a!forEach(items:local!historicoPiloto.data, expression:'recordType!{696285d3-cb21-4f27-adce-66354ebf2b89}SCA2 Tarea'('recordType!{696285d3-cb21-4f27-adce-66354ebf2b89}SCA2 Tarea.fields.{82a6a3b4-5afe-4dd3-a7f3-46f806490910}id':index(fv!item,'recordType!{236c22e1-f0fb-4186-b235-72c3397b5241}SCA2 Tarea Hist.fields.{f824d911-30eb-4329-a43b-3921fa3ab9eb}id',null),
'recordType!{696285d3-cb21-4f27-adce-66354ebf2b89}SCA2 Tarea.fields.{32e5a534-ad1a-4f96-b824-41690f0aba43}idSolicitud':index(fv!item,'recordType!{236c22e1-f0fb-4186-b235-72c3397b5241}SCA2 Tarea Hist.fields.{c266d3ba-4963-4d00-a167-66e46d87b0d0}idSolicitud',null),
'recordType!{696285d3-cb21-4f27-adce-66354ebf2b89}SCA2 Tarea.fields.{dcf12abd-ff89-48aa-955b-9d099c4ff24a}numPoliza':index(fv!item,'recordType!{236c22e1-f0fb-4186-b235-72c3397b5241}SCA2 Tarea Hist.fields.{9a4022b9-c640-4610-a202-6e87f20014e4}numPoliza',null),
'recordType!{696285d3-cb21-4f27-adce-66354ebf2b89}SCA2 Tarea.fields.{892f047d-1737-4a64-9c7e-81e0ff00b563}nombreTarea':index(fv!item,'recordType!{236c22e1-f0fb-4186-b235-72c3397b5241}SCA2 Tarea Hist.fields.{cebc2e55-95fc-47d1-b92d-d7cca3b24bc5}nombreTarea',null),
'recordType!{696285d3-cb21-4f27-adce-66354ebf2b89}SCA2 Tarea.fields.{1a10cef3-4704-407c-8c2d-5ff372a15121}tipo':index(fv!item,'recordType!{236c22e1-f0fb-4186-b235-72c3397b5241}SCA2 Tarea Hist.fields.{12fe3737-04f5-47c9-b4ed-d152ba2e42ee}tipo',null),
'recordType!{696285d3-cb21-4f27-adce-66354ebf2b89}SCA2 Tarea.fields.{e7be363c-399e-48a5-9242-3b2a65680f0f}estado':index(fv!item,'recordType!{236c22e1-f0fb-4186-b235-72c3397b5241}SCA2 Tarea Hist.fields.{c6049978-a256-4618-9c15-8bf2257c5800}estado',null),
'recordType!{696285d3-cb21-4f27-adce-66354ebf2b89}SCA2 Tarea.fields.{b06d9250-9260-4788-87f1-041d09d9ac86}proceso':index(fv!item,'recordType!{236c22e1-f0fb-4186-b235-72c3397b5241}SCA2 Tarea Hist.fields.{5d6e1472-0a0b-4823-ab4f-845caeec94cd}proceso',null),
'recordType!{696285d3-cb21-4f27-adce-66354ebf2b89}SCA2 Tarea.fields.{d030a7c6-ad29-42ee-935f-f2b898834ae7}propietario':index(fv!item,'recordType!{236c22e1-f0fb-4186-b235-72c3397b5241}SCA2 Tarea Hist.fields.{e282162c-75a8-49d3-8275-f65774935c65}propietario',null),
'recordType!{696285d3-cb21-4f27-adce-66354ebf2b89}SCA2 Tarea.fields.{ca504656-ecb9-4d9a-9930-639d875198fb}asignadoA':index(fv!item,'recordType!{236c22e1-f0fb-4186-b235-72c3397b5241}SCA2 Tarea Hist.fields.{b342574d-bdcb-42e1-9a19-900e2c4ea7d1}asignadoA',null),
'recordType!{696285d3-cb21-4f27-adce-66354ebf2b89}SCA2 Tarea.fields.{07a5e61d-e9af-47dd-8e7d-293ce1ff7a00}grupo':index(fv!item,'recordType!{236c22e1-f0fb-4186-b235-72c3397b5241}SCA2 Tarea Hist.fields.{a8373f21-80cd-4778-a006-dcaf287296ad}grupo',null),
'recordType!{696285d3-cb21-4f27-adce-66354ebf2b89}SCA2 Tarea.fields.{1fdfaf95-abc2-47ce-b6bd-651b72d09bef}prioridad':index(fv!item,'recordType!{236c22e1-f0fb-4186-b235-72c3397b5241}SCA2 Tarea Hist.fields.{56245236-8556-43ca-8a9e-c6e80de1b38e}prioridad',null),
'recordType!{696285d3-cb21-4f27-adce-66354ebf2b89}SCA2 Tarea.fields.{b563186d-85c1-43ca-b9ec-74548e606e12}fechaCreacion':index(fv!item,'recordType!{236c22e1-f0fb-4186-b235-72c3397b5241}SCA2 Tarea Hist.fields.{57827ff0-bcbf-4f5d-99f2-1b4934160973}fechaCreacion',null),
'recordType!{696285d3-cb21-4f27-adce-66354ebf2b89}SCA2 Tarea.fields.{9630cc5f-a395-4247-9fa1-5eaf51984c08}fechaCaducidad':index(fv!item,'recordType!{236c22e1-f0fb-4186-b235-72c3397b5241}SCA2 Tarea Hist.fields.{a699907e-5197-4c27-9a3e-f08907edc876}fechaCaducidad',null),
'recordType!{696285d3-cb21-4f27-adce-66354ebf2b89}SCA2 Tarea.fields.{fbf2e73f-38cb-4db5-abf6-50d8b7392118}fechaCaptura':index(fv!item,'recordType!{236c22e1-f0fb-4186-b235-72c3397b5241}SCA2 Tarea Hist.fields.{710a8481-799d-46e4-90f3-2b51023a5837}fechaCaptura',null),
'recordType!{696285d3-cb21-4f27-adce-66354ebf2b89}SCA2 Tarea.fields.{ba1b2a33-3e00-4e18-96bf-d3cfd74f342b}fechaCierre':index(fv!item,'recordType!{236c22e1-f0fb-4186-b235-72c3397b5241}SCA2 Tarea Hist.fields.{137bf403-1043-47c9-97a2-2c6d03075ce2}fechaCierre',null),
'recordType!{696285d3-cb21-4f27-adce-66354ebf2b89}SCA2 Tarea.fields.{c2342291-e07f-457b-9f1b-311b528a9cc6}dueEnviado':index(fv!item,'recordType!{236c22e1-f0fb-4186-b235-72c3397b5241}SCA2 Tarea Hist.fields.{2df7f9f0-c75f-47c0-9779-21eb12981fa2}dueEnviado',null),
'recordType!{696285d3-cb21-4f27-adce-66354ebf2b89}SCA2 Tarea.fields.{90ecf1b6-4da4-477f-923b-d4ad9431fa98}tokenTarea':index(fv!item,'recordType!{236c22e1-f0fb-4186-b235-72c3397b5241}SCA2 Tarea Hist.fields.{831a7011-854f-4a90-8abe-544b7de8145c}tokenTarea',null))))), a!queryRecordType(
            recordType: 'recordType!{696285d3-cb21-4f27-adce-66354ebf2b89}SCA2 Tarea',
            filters: a!queryLogicalExpression(
              operator: "AND",
              filters: {
                a!queryFilter(
                  field: 'recordType!{696285d3-cb21-4f27-adce-66354ebf2b89}SCA2 Tarea.fields.{32e5a534-ad1a-4f96-b824-41690f0aba43}idSolicitud',
                  operator: "=",
                  value: ri!idSolicitud
                ),
                a!queryFilter(
                  field: 'recordType!{696285d3-cb21-4f27-adce-66354ebf2b89}SCA2 Tarea.fields.{e7be363c-399e-48a5-9242-3b2a65680f0f}estado',
                  operator: "=",
                  value: cons!SCA2_TXT_ESTADO_TAREA_PENDIENTE
                ),
                a!queryFilter(
                  field: 'recordType!{696285d3-cb21-4f27-adce-66354ebf2b89}SCA2 Tarea.fields.{1a10cef3-4704-407c-8c2d-5ff372a15121}tipo',
                  operator: "starts with",
                  value: cons!SCA2_TXT_ACCION_MECANIZAR
                )
              }
            ),
            pagingInfo: a!pagingInfo(
              startIndex: 1,
              batchSize: 1,
              sort: a!sortInfo(
                field: 'recordType!{696285d3-cb21-4f27-adce-66354ebf2b89}SCA2 Tarea.fields.{82a6a3b4-5afe-4dd3-a7f3-46f806490910}id',
                ascending: false
              )
            )
          )),
          "data",
          {}
        ),
        1,
        null
      )
    ),
    refreshOnVarChange: { local!hecho, local!comprobarAhora },
    refreshInterval: cons!SCA2_VAL_ESPERA_DECISION_SONDEO_SEGUNDOS / 60
  ),
  /* Paridad SCA_GenerarSolicitudPopup(mecanizar: true): la frase de redirección depende del resultado CORE (CA FINALIZADA NEGATIVA), no de que la tarea MECANIZAR ya exista */
  local!caNegativa: a!refreshVariable(
    value: if(
      or(
        not(local!hecho),
        a!isNullOrEmpty(ri!idSolicitud),
        not(local!accionCerrada)
      ),
      false,
      a!isNotNullOrEmpty(
        reject(
          fn!isnull,
          a!forEach(
            items: a!defaultValue(
              index(
                rule!SCA2_consultaGestion(codSolicitud: ri!idSolicitud),
                "MSSConsultaGestion",
                {}
              ),
              {}
            ),
            expression: if(
              and(
                tostring(index(fv!item, "accionRealizada", "")) = "2",
                upper(
                  tostring(
                    a!defaultValue(index(fv!item, "codEstGestion", null), "")
                  )
                ) = "FINALIZADA NEGATIVA"
              ),
              fv!item,
              null
            )
          )
        )
      )
    ),
    refreshOnVarChange: { local!hecho, local!accionCerrada, local!comprobarAhora }
  ),
  /* CA negativa cuya decisión posterior NO crea tarea MECANIZAR (NO MECANIZAR → IR A NIVEL / FIN PROCESO / otra acción): ACEPTAR vuelve al buscador como en SCA */
  local!decisionSinMecanizar: and(
    local!hecho,
    local!caNegativa,
    a!isNullOrEmpty(local!tareaMecanizar),
    or(
      a!isNotNullOrEmpty(local!tareaPendiente),
      contains(
        {
          "FIN",
          cons!SCA2_TXT_ESTADO_SOL_FINALIZADA,
          "FINALIZADA_ANULADA",
          "FINALIZADA_RECHAZADA_ANULACION",
          cons!SCA2_TXT_ESTADO_SOL_FINALIZADA_POSITIVO,
          "FINALIZADA_NEGATIVO",
          "FINALIZADA_CANCELADA",
          "RECHAZADA",
          "CANCELADA",
          cons!SCA2_TXT_ESTADO_SOL_CADUCADA,
          cons!SCA2_TXT_ESTADO_TAREA_PENDIENTE,
          "PDTE_REDIRECCION_VIDA",
          "ERROR",
          "ERROR_DECISION"
        },
        upper(tostring(local!estadoSolPoll))
      ),
      local!esperaAgotada
    )
  ),
  /* R42-A: si la acción ya está cerrada pero la decisión aún no ha creado la siguiente tarea ni cerrado la solicitud (respaldo/sondeo), se sigue esperando: evita habilitar ACEPTAR antes de tiempo */
  local!esperandoDecision: and(
    local!hecho,
    local!pantallaActual <> "MECANIZACION",
    local!accionCerrada,
    not(local!accionPospuesta),
    not(local!caNegativa),
    a!isNullOrEmpty(local!tareaPendiente),
    a!isNullOrEmpty(local!tareaMecanizar),
    a!isNotNullOrEmpty(local!estadoSolPoll),
    not(
      or(
        left(upper(tostring(local!estadoSolPoll)), 9) = "FINALIZAD",
        contains(
          {
            "FIN",
            "RECHAZADA",
            "CANCELADA",
            upper(cons!SCA2_TXT_ESTADO_SOL_CADUCADA),
            "PDTE_REDIRECCION_VIDA",
            "ERROR",
            "ERROR_DECISION"
          },
          upper(tostring(local!estadoSolPoll))
        )
      )
    ),
    not(local!esperaAgotada)
  ),
  /* R29-A (analista 23/10): siguiente tarea de la solicitud creada por el motor tras completar la acción.
     ACEPTAR la abre aquí mismo (sin pasar por el buscador) si está asignada al usuario conectado; si no, va al Detalle.
     Las tareas de nivel > 1 (p. ej. CONTRA ANULAR NIVEL 2) se abren desde el Detalle con RETOMAR (registra la captura en CORE, R24 #12). */
  local!sigTipo: upper(
    a!defaultValue(
      tostring(
        index(
          local!tareaPendiente,
          'recordType!{696285d3-cb21-4f27-adce-66354ebf2b89}SCA2 Tarea.fields.{1a10cef3-4704-407c-8c2d-5ff372a15121}tipo',
          null
        )
      ),
      ""
    )
  ),
  local!sigNombre: a!defaultValue(
    tostring(
      index(
        local!tareaPendiente,
        'recordType!{696285d3-cb21-4f27-adce-66354ebf2b89}SCA2 Tarea.fields.{892f047d-1737-4a64-9c7e-81e0ff00b563}nombreTarea',
        null
      )
    ),
    ""
  ),
  local!sigPantalla: if(
    search("NIVEL", local!sigTipo) > 0,
    "",
    if(
      left(local!sigTipo, 6) = "CONTRA",
      cons!SCA2_TXT_ACCION_CONTRA_ANULAR,
      if(
        left(local!sigTipo, 9) = cons!SCA2_TXT_ACCION_MECANIZAR,
        "MECANIZACION",
        if(
          local!sigTipo = cons!SCA2_TXT_CONTACTO_VERTI,
          cons!SCA2_TXT_CONTACTO_VERTI,
          if(
            left(local!sigTipo, 3) = "ACC",
            "ACC ADM",
            if(
              left(local!sigTipo, 12) = cons!SCA2_TXT_ACCION_AUTORIZACION,
              cons!SCA2_TXT_ACCION_AUTORIZACION,
              ""
            )
          )
        )
      )
    )
  ),
  local!sigEsMia: and(
    a!isNotNullOrEmpty(local!tareaPendiente),
    upper(
      a!defaultValue(
        tostring(
          index(
            local!tareaPendiente,
            'recordType!{696285d3-cb21-4f27-adce-66354ebf2b89}SCA2 Tarea.fields.{ca504656-ecb9-4d9a-9930-639d875198fb}asignadoA',
            null
          )
        ),
        ""
      )
    ) = upper(tostring(loggedInUser()))
  ),
  /* R51-B MEJ-03: la siguiente tarea no se abre aquí (se gestiona desde el Detalle) */
  local!sigEnDetalle: and(
    local!pantallaActual <> "MECANIZACION",
    a!isNotNullOrEmpty(local!tareaPendiente),
    a!isNullOrEmpty(local!tareaMecanizar),
    not(local!accionEnCurso),
    not(
      and(
        or(
          local!sigEsMia,
          and(
            local!sigTipo = cons!SCA2_TXT_CONTACTO_VERTI,
            a!isNullOrEmpty(index(local!tareaPendiente, 'recordType!{696285d3-cb21-4f27-adce-66354ebf2b89}SCA2 Tarea.fields.{ca504656-ecb9-4d9a-9930-639d875198fb}asignadoA', null))
          )
        ),
        local!sigPantalla <> ""
      )
    )
  ),
  /* R51-B MEJ-03 (negocio 16/11/2026): texto propio para Contra Anular Nivel 2 y para Gestión Verti/vencimiento */
  local!msgGuardadoSiguiente: if(
    and(local!sigEnDetalle, local!sigTipo = "CONTRA ANULAR NIVEL 2"),
    cons!SCA2_TXT_MSG_GUARDADO_CA_NIVEL2,
    if(
      and(local!sigEnDetalle, local!sigTipo = cons!SCA2_TXT_CONTACTO_VERTI),
      cons!SCA2_TXT_MSG_GUARDADO_SIN_SIGUIENTE,
      ""
    )
  ),
  if(
    ri!accionAbierta,
    {
      /* VOLVER AL DETALLE: navegación a la página del Detalle (recarga completa, como vuelve SCA por navegación) */
      a!richTextDisplayField(
        labelPosition: "COLLAPSED",
        value: a!richTextItem(
          text: {
            a!richTextIcon(icon: "arrow-left"),
            " VOLVER AL DETALLE"
          },
          link: a!safeLink(
            uri: a!urlForSite(
              sitePage: 'site!{bb62c468-0f71-4985-980a-6db65a9dc1f5}SCA2 Anulaciones.pages.{ee42d0ad-aae1-442e-be8e-3e954e6a193d}buscador',
              urlParameters: a!map(idSolicitud: ri!idSolicitud)
            ),
            openLinkIn: "SAME_TAB"
          ),
          linkStyle: "STANDALONE",
          color: cons!SCA2_VAL_COLOR_ROJO
        ),
        align: "RIGHT"
      ),
      if(
        local!hecho,
        /* Popup paridad SCA_PopUpMensajeAutorizacion (CORRECTO) — ACEPTAR vuelve al buscador */
        a!cardLayout(
          contents: {
            a!richTextDisplayField(
              labelPosition: "COLLAPSED",
              value: a!richTextIcon(
                icon: "check-circle",
                color: "SECONDARY",
                size: "EXTRA_LARGE"
              ),
              align: "CENTER"
            ),
            a!horizontalLine(),
            a!richTextDisplayField(
              labelPosition: "COLLAPSED",
              value: a!richTextItem(
                text: "CORRECTO",
                style: "STRONG",
                size: "MEDIUM_PLUS"
              ),
              align: "CENTER"
            ),
            a!richTextDisplayField(
              labelPosition: "COLLAPSED",
              value: a!richTextItem(
                text: if(
                  local!msgGuardadoSiguiente = "",
                  "Los datos se han guardado correctamente",
                  local!msgGuardadoSiguiente
                ),
                style: "PLAIN",
                size: "MEDIUM"
              ),
              align: "CENTER"
            ),
            a!richTextDisplayField(
              labelPosition: "COLLAPSED",
              value: a!richTextItem(
                text: if(
                  local!pantallaActual = "MECANIZACION",
                  "La anulación se ha lanzado al sistema de emisión.",
                  "Se va a redirigir a la anulación."
                ),
                style: "PLAIN",
                size: "MEDIUM"
              ),
              align: "CENTER",
              showWhen: if(
                local!pantallaActual = "MECANIZACION",
                or(
                  local!anularPulsado,
                  local!anulacionEnviada
                ),
                a!isNotNullOrEmpty(local!tareaMecanizar)
              )
            ),
            /* R28 (23/10): panel «Inducción Verti (componente Inducir Cliente)» (rule!SCA2_InduccionVertiPanel, R26) retirado:
             el componente se ejecuta entero, síncrono y encadenado tras ANULAR PÓLIZA (a!startProcessLink + Sub-Process en CMD Mecanizar). */
            a!richTextDisplayField(
              labelPosition: "COLLAPSED",
              value: a!richTextItem(
                text: "Comprobando si procede la inducción Verti/vencimiento… pulse ACEPTAR de nuevo en unos segundos.",
                style: "PLAIN",
                size: "MEDIUM"
              ),
              align: "CENTER",
              showWhen: and(
                local!comprobandoInduccion,
                local!pantallaActual = "MECANIZACION",
                local!hecho
              )
            ),
            a!richTextDisplayField(
              labelPosition: "COLLAPSED",
              value: a!richTextItem(
                text: "Procesando la decisión de la solicitud…",
                style: "PLAIN",
                size: "MEDIUM"
              ),
              align: "CENTER",
              showWhen: and(
                local!pantallaActual <> "MECANIZACION",
                or(
                  local!accionEnCurso,
                  local!esperandoDecision,
                  and(
                    local!caNegativa,
                    a!isNullOrEmpty(local!tareaMecanizar),
                    not(local!decisionSinMecanizar)
                  )
                )
              )
            ),
            /* R42-A: la acción se lanza síncrona; si al volver aún no está la siguiente gestión se mantiene el sondeo con aviso y COMPROBAR AHORA */
            a!richTextDisplayField(
              labelPosition: "COLLAPSED",
              value: a!richTextItem(
                text: cons!SCA2_TXT_ESPERA_DECISION_ADICIONAL,
                style: "PLAIN",
                size: "MEDIUM"
              ),
              align: "CENTER",
              showWhen: and(
                local!pantallaActual <> "MECANIZACION",
                or(
                  local!accionEnCurso,
                  local!esperandoDecision,
                  and(
                    local!caNegativa,
                    a!isNullOrEmpty(local!tareaMecanizar),
                    not(local!decisionSinMecanizar)
                  )
                )
              )
            ),
            a!buttonArrayLayout(
              buttons: a!buttonWidget(
                label: cons!SCA2_TXT_COMPROBAR_AHORA,
                style: "OUTLINE",
                color: cons!SCA2_VAL_COLOR_ROJO,
                saveInto: a!save(local!comprobarAhora, local!comprobarAhora + 1)
              ),
              align: "CENTER",
              showWhen: or(
                and(
                local!pantallaActual <> "MECANIZACION",
                or(
                  local!accionEnCurso,
                  local!esperandoDecision,
                  and(
                    local!caNegativa,
                    a!isNullOrEmpty(local!tareaMecanizar),
                    not(local!decisionSinMecanizar)
                  )
                )
              ),
                and(
                  local!comprobandoInduccion,
                  local!pantallaActual = "MECANIZACION",
                  local!hecho
                )
              )
            ),
            /* R29-A: aviso de la siguiente tarea (no MECANIZAR: esa ya tiene «Se va a redirigir a la anulación.») */
            a!richTextDisplayField(
              labelPosition: "COLLAPSED",
              value: a!richTextItem(
                text: if(
                  /* R45-C C2: la Gestión Verti/Vencimiento sin asignar (grupo SCA2) también se abre; nunca la asignada a otro usuario */
                  and(or(local!sigEsMia, and(local!sigTipo = cons!SCA2_TXT_CONTACTO_VERTI, a!isNullOrEmpty(index(local!tareaPendiente, 'recordType!{696285d3-cb21-4f27-adce-66354ebf2b89}SCA2 Tarea.fields.{ca504656-ecb9-4d9a-9930-639d875198fb}asignadoA', null)))), local!sigPantalla <> ""),
                  "Se va a redirigir a la siguiente tarea: " & proper(local!sigNombre) & ".",
                  "La siguiente tarea (" & proper(local!sigNombre) & ") se gestiona desde el Detalle de la solicitud."
                ),
                style: "PLAIN",
                size: "MEDIUM"
              ),
              align: "CENTER",
              showWhen: and(
                local!pantallaActual <> "MECANIZACION",
                a!isNotNullOrEmpty(local!tareaPendiente),
                a!isNullOrEmpty(local!tareaMecanizar),
                not(local!accionEnCurso),
                local!msgGuardadoSiguiente = ""
              )
            ),
            /* R48-A: espera de la decisión agotada sin siguiente gestión ni cierre: mensaje claro (ACEPTAR ya queda habilitado para salir) */
            a!richTextDisplayField(
              labelPosition: "COLLAPSED",
              value: a!richTextItem(
                text: cons!SCA2_TXT_ESPERA_AGOTADA & if(a!isNullOrEmpty(ri!idSolicitud), "", " Solicitud: " & ri!idSolicitud & "."),
                style: "PLAIN",
                size: "MEDIUM"
              ),
              align: "CENTER",
              showWhen: and(
                local!pantallaActual <> "MECANIZACION",
                local!esperaAgotada,
                local!accionCerrada,
                not(local!accionPospuesta),
                not(local!caNegativa),
                a!isNullOrEmpty(local!tareaPendiente),
                a!isNullOrEmpty(local!tareaMecanizar),
                not(
                  or(
                    left(upper(tostring(local!estadoSolPoll)), 9) = "FINALIZAD",
                    contains(
                      {"FIN", "RECHAZADA", "CANCELADA", upper(cons!SCA2_TXT_ESTADO_SOL_CADUCADA), "PDTE_REDIRECCION_VIDA", "ERROR", "ERROR_DECISION"},
                      upper(tostring(local!estadoSolPoll))
                    )
                  )
                )
              )
            ),
            a!richTextDisplayField(
              labelPosition: "COLLAPSED",
              value: a!richTextItem(
                text: "No se ha podido abrir la pantalla de anulación. Consulte el Detalle de la solicitud.",
                style: "PLAIN",
                size: "MEDIUM"
              ),
              align: "CENTER",
              showWhen: and(
                local!pantallaActual <> "MECANIZACION",
                local!decisionSinMecanizar,
                local!esperaAgotada,
                a!isNullOrEmpty(local!tareaPendiente)
              )
            ),
            a!buttonLayout(
              primaryButtons: a!buttonWidget(
                label: "ACEPTAR",
                style: "SOLID",
                color: cons!SCA2_VAL_COLOR_ROJO,
                disabled: or(
                  local!accionEnCurso,
                  local!esperandoDecision,
                  and(
                    local!pantallaActual <> "MECANIZACION",
                    local!caNegativa,
                    a!isNullOrEmpty(local!tareaMecanizar),
                    not(local!decisionSinMecanizar)
                  )
                ),
                saveInto: if(
                  local!pantallaActual = "MECANIZACION",
                  /* Tras ANULAR PÓLIZA: si el motor pidió inducción, CMD Mecanizar ha creado la tarea VERTI → se abre la pantalla de inducción en la misma cadena */
                  a!localVariables(
                    local!tareaVerti: index(
                      index(
                        if(local!esHistPiloto, a!localVariables(local!historicoPiloto:a!queryRecordType(
                          recordType: 'recordType!{236c22e1-f0fb-4186-b235-72c3397b5241}SCA2 Tarea Hist',
                          filters: a!queryLogicalExpression(
                            operator: "AND",
                            filters: {
                              a!queryFilter(
                                field: 'recordType!{236c22e1-f0fb-4186-b235-72c3397b5241}SCA2 Tarea Hist.fields.{c266d3ba-4963-4d00-a167-66e46d87b0d0}idSolicitud',
                                operator: "=",
                                value: ri!idSolicitud
                              ),
                              a!queryFilter(
                                field: 'recordType!{236c22e1-f0fb-4186-b235-72c3397b5241}SCA2 Tarea Hist.fields.{c6049978-a256-4618-9c15-8bf2257c5800}estado',
                                operator: "=",
                                value: cons!SCA2_TXT_ESTADO_TAREA_PENDIENTE
                              ),
                              a!queryFilter(
                                field: 'recordType!{236c22e1-f0fb-4186-b235-72c3397b5241}SCA2 Tarea Hist.fields.{12fe3737-04f5-47c9-b4ed-d152ba2e42ee}tipo',
                                operator: "=",
                                value: cons!SCA2_TXT_CONTACTO_VERTI
                              )
                            }
                          ),
                          fields: {
                            'recordType!{236c22e1-f0fb-4186-b235-72c3397b5241}SCA2 Tarea Hist.fields.{f824d911-30eb-4329-a43b-3921fa3ab9eb}id'
                          },
                          pagingInfo: a!pagingInfo(
                            startIndex: 1,
                            batchSize: 1,
                            sort: a!sortInfo(
                              field: 'recordType!{236c22e1-f0fb-4186-b235-72c3397b5241}SCA2 Tarea Hist.fields.{f824d911-30eb-4329-a43b-3921fa3ab9eb}id',
                              ascending: false
                            )
                          ),
                          fetchTotalCount: false
                        ), a!update(local!historicoPiloto, "data", a!forEach(items:local!historicoPiloto.data, expression:'recordType!{696285d3-cb21-4f27-adce-66354ebf2b89}SCA2 Tarea'('recordType!{696285d3-cb21-4f27-adce-66354ebf2b89}SCA2 Tarea.fields.{82a6a3b4-5afe-4dd3-a7f3-46f806490910}id':index(fv!item,'recordType!{236c22e1-f0fb-4186-b235-72c3397b5241}SCA2 Tarea Hist.fields.{f824d911-30eb-4329-a43b-3921fa3ab9eb}id',null),
'recordType!{696285d3-cb21-4f27-adce-66354ebf2b89}SCA2 Tarea.fields.{32e5a534-ad1a-4f96-b824-41690f0aba43}idSolicitud':index(fv!item,'recordType!{236c22e1-f0fb-4186-b235-72c3397b5241}SCA2 Tarea Hist.fields.{c266d3ba-4963-4d00-a167-66e46d87b0d0}idSolicitud',null),
'recordType!{696285d3-cb21-4f27-adce-66354ebf2b89}SCA2 Tarea.fields.{dcf12abd-ff89-48aa-955b-9d099c4ff24a}numPoliza':index(fv!item,'recordType!{236c22e1-f0fb-4186-b235-72c3397b5241}SCA2 Tarea Hist.fields.{9a4022b9-c640-4610-a202-6e87f20014e4}numPoliza',null),
'recordType!{696285d3-cb21-4f27-adce-66354ebf2b89}SCA2 Tarea.fields.{892f047d-1737-4a64-9c7e-81e0ff00b563}nombreTarea':index(fv!item,'recordType!{236c22e1-f0fb-4186-b235-72c3397b5241}SCA2 Tarea Hist.fields.{cebc2e55-95fc-47d1-b92d-d7cca3b24bc5}nombreTarea',null),
'recordType!{696285d3-cb21-4f27-adce-66354ebf2b89}SCA2 Tarea.fields.{1a10cef3-4704-407c-8c2d-5ff372a15121}tipo':index(fv!item,'recordType!{236c22e1-f0fb-4186-b235-72c3397b5241}SCA2 Tarea Hist.fields.{12fe3737-04f5-47c9-b4ed-d152ba2e42ee}tipo',null),
'recordType!{696285d3-cb21-4f27-adce-66354ebf2b89}SCA2 Tarea.fields.{e7be363c-399e-48a5-9242-3b2a65680f0f}estado':index(fv!item,'recordType!{236c22e1-f0fb-4186-b235-72c3397b5241}SCA2 Tarea Hist.fields.{c6049978-a256-4618-9c15-8bf2257c5800}estado',null),
'recordType!{696285d3-cb21-4f27-adce-66354ebf2b89}SCA2 Tarea.fields.{b06d9250-9260-4788-87f1-041d09d9ac86}proceso':index(fv!item,'recordType!{236c22e1-f0fb-4186-b235-72c3397b5241}SCA2 Tarea Hist.fields.{5d6e1472-0a0b-4823-ab4f-845caeec94cd}proceso',null),
'recordType!{696285d3-cb21-4f27-adce-66354ebf2b89}SCA2 Tarea.fields.{d030a7c6-ad29-42ee-935f-f2b898834ae7}propietario':index(fv!item,'recordType!{236c22e1-f0fb-4186-b235-72c3397b5241}SCA2 Tarea Hist.fields.{e282162c-75a8-49d3-8275-f65774935c65}propietario',null),
'recordType!{696285d3-cb21-4f27-adce-66354ebf2b89}SCA2 Tarea.fields.{ca504656-ecb9-4d9a-9930-639d875198fb}asignadoA':index(fv!item,'recordType!{236c22e1-f0fb-4186-b235-72c3397b5241}SCA2 Tarea Hist.fields.{b342574d-bdcb-42e1-9a19-900e2c4ea7d1}asignadoA',null),
'recordType!{696285d3-cb21-4f27-adce-66354ebf2b89}SCA2 Tarea.fields.{07a5e61d-e9af-47dd-8e7d-293ce1ff7a00}grupo':index(fv!item,'recordType!{236c22e1-f0fb-4186-b235-72c3397b5241}SCA2 Tarea Hist.fields.{a8373f21-80cd-4778-a006-dcaf287296ad}grupo',null),
'recordType!{696285d3-cb21-4f27-adce-66354ebf2b89}SCA2 Tarea.fields.{1fdfaf95-abc2-47ce-b6bd-651b72d09bef}prioridad':index(fv!item,'recordType!{236c22e1-f0fb-4186-b235-72c3397b5241}SCA2 Tarea Hist.fields.{56245236-8556-43ca-8a9e-c6e80de1b38e}prioridad',null),
'recordType!{696285d3-cb21-4f27-adce-66354ebf2b89}SCA2 Tarea.fields.{b563186d-85c1-43ca-b9ec-74548e606e12}fechaCreacion':index(fv!item,'recordType!{236c22e1-f0fb-4186-b235-72c3397b5241}SCA2 Tarea Hist.fields.{57827ff0-bcbf-4f5d-99f2-1b4934160973}fechaCreacion',null),
'recordType!{696285d3-cb21-4f27-adce-66354ebf2b89}SCA2 Tarea.fields.{9630cc5f-a395-4247-9fa1-5eaf51984c08}fechaCaducidad':index(fv!item,'recordType!{236c22e1-f0fb-4186-b235-72c3397b5241}SCA2 Tarea Hist.fields.{a699907e-5197-4c27-9a3e-f08907edc876}fechaCaducidad',null),
'recordType!{696285d3-cb21-4f27-adce-66354ebf2b89}SCA2 Tarea.fields.{fbf2e73f-38cb-4db5-abf6-50d8b7392118}fechaCaptura':index(fv!item,'recordType!{236c22e1-f0fb-4186-b235-72c3397b5241}SCA2 Tarea Hist.fields.{710a8481-799d-46e4-90f3-2b51023a5837}fechaCaptura',null),
'recordType!{696285d3-cb21-4f27-adce-66354ebf2b89}SCA2 Tarea.fields.{ba1b2a33-3e00-4e18-96bf-d3cfd74f342b}fechaCierre':index(fv!item,'recordType!{236c22e1-f0fb-4186-b235-72c3397b5241}SCA2 Tarea Hist.fields.{137bf403-1043-47c9-97a2-2c6d03075ce2}fechaCierre',null),
'recordType!{696285d3-cb21-4f27-adce-66354ebf2b89}SCA2 Tarea.fields.{c2342291-e07f-457b-9f1b-311b528a9cc6}dueEnviado':index(fv!item,'recordType!{236c22e1-f0fb-4186-b235-72c3397b5241}SCA2 Tarea Hist.fields.{2df7f9f0-c75f-47c0-9779-21eb12981fa2}dueEnviado',null),
'recordType!{696285d3-cb21-4f27-adce-66354ebf2b89}SCA2 Tarea.fields.{90ecf1b6-4da4-477f-923b-d4ad9431fa98}tokenTarea':index(fv!item,'recordType!{236c22e1-f0fb-4186-b235-72c3397b5241}SCA2 Tarea Hist.fields.{831a7011-854f-4a90-8abe-544b7de8145c}tokenTarea',null))))), a!queryRecordType(
                          recordType: 'recordType!{696285d3-cb21-4f27-adce-66354ebf2b89}SCA2 Tarea',
                          filters: a!queryLogicalExpression(
                            operator: "AND",
                            filters: {
                              a!queryFilter(
                                field: 'recordType!{696285d3-cb21-4f27-adce-66354ebf2b89}SCA2 Tarea.fields.{32e5a534-ad1a-4f96-b824-41690f0aba43}idSolicitud',
                                operator: "=",
                                value: ri!idSolicitud
                              ),
                              a!queryFilter(
                                field: 'recordType!{696285d3-cb21-4f27-adce-66354ebf2b89}SCA2 Tarea.fields.{e7be363c-399e-48a5-9242-3b2a65680f0f}estado',
                                operator: "=",
                                value: cons!SCA2_TXT_ESTADO_TAREA_PENDIENTE
                              ),
                              a!queryFilter(
                                field: 'recordType!{696285d3-cb21-4f27-adce-66354ebf2b89}SCA2 Tarea.fields.{1a10cef3-4704-407c-8c2d-5ff372a15121}tipo',
                                operator: "=",
                                value: cons!SCA2_TXT_CONTACTO_VERTI
                              )
                            }
                          ),
                          fields: {
                            'recordType!{696285d3-cb21-4f27-adce-66354ebf2b89}SCA2 Tarea.fields.{82a6a3b4-5afe-4dd3-a7f3-46f806490910}id'
                          },
                          pagingInfo: a!pagingInfo(
                            startIndex: 1,
                            batchSize: 1,
                            sort: a!sortInfo(
                              field: 'recordType!{696285d3-cb21-4f27-adce-66354ebf2b89}SCA2 Tarea.fields.{82a6a3b4-5afe-4dd3-a7f3-46f806490910}id',
                              ascending: false
                            )
                          ),
                          fetchTotalCount: false
                        )),
                        "data",
                        {}
                      ),
                      1,
                      null
                    ),
                    /* Lectura fresca en el clic: CMD Mecanizar es asíncrono (tarea VERTI o MECANIZADA/ANL); mientras siga en MECANIZAR sin decidir, el popup se mantiene */
                    local!solAhora: index(
                      index(
                        if(local!esHistPiloto, a!localVariables(local!historicoPiloto:a!queryRecordType(
                          recordType: 'recordType!{3af38605-67f3-4f9e-971c-7fd784e69d87}SCA2 Solicitud Hist',
                          filters: a!queryLogicalExpression(
                            operator: "AND",
                            filters: {
                              a!queryFilter(
                                field: 'recordType!{3af38605-67f3-4f9e-971c-7fd784e69d87}SCA2 Solicitud Hist.fields.{d60c2f2e-2350-449b-9e99-6cf1f99d416a}idSolicitud',
                                operator: "=",
                                value: ri!idSolicitud
                              )
                            }
                          ),
                          fields: {
                            'recordType!{3af38605-67f3-4f9e-971c-7fd784e69d87}SCA2 Solicitud Hist.fields.{3aa9d6df-4b99-4037-824b-453b37779f73}interfazActiva',
                            'recordType!{3af38605-67f3-4f9e-971c-7fd784e69d87}SCA2 Solicitud Hist.fields.{4272a33f-e815-4248-9cff-88b36ccc2ea6}procesoActivo',
                            'recordType!{3af38605-67f3-4f9e-971c-7fd784e69d87}SCA2 Solicitud Hist.fields.{47bee02b-c64d-4853-ba1e-6e8b094283f8}estadoSolicitud'
                          },
                          pagingInfo: a!pagingInfo(startIndex: 1, batchSize: 1),
                          fetchTotalCount: false
                        ), a!update(local!historicoPiloto, "data", a!forEach(items:local!historicoPiloto.data, expression:'recordType!{c531595c-c3b5-454c-a355-8145e7e27e9a}SCA2 Solicitud'('recordType!{c531595c-c3b5-454c-a355-8145e7e27e9a}SCA2 Solicitud.fields.{11313fc1-239e-4e39-9a00-d8494bcd63c2}id':index(fv!item,'recordType!{3af38605-67f3-4f9e-971c-7fd784e69d87}SCA2 Solicitud Hist.fields.{9920c5fb-b429-4b80-9269-f72bdaee1ea8}id',null),
'recordType!{c531595c-c3b5-454c-a355-8145e7e27e9a}SCA2 Solicitud.fields.{f2b6f90b-183b-493e-81c1-d1dd65a6cbd9}idSolicitud':index(fv!item,'recordType!{3af38605-67f3-4f9e-971c-7fd784e69d87}SCA2 Solicitud Hist.fields.{d60c2f2e-2350-449b-9e99-6cf1f99d416a}idSolicitud',null),
'recordType!{c531595c-c3b5-454c-a355-8145e7e27e9a}SCA2 Solicitud.fields.{ea9a37fd-f033-4f83-ad3d-55d6d4a8ae7b}numPoliza':index(fv!item,'recordType!{3af38605-67f3-4f9e-971c-7fd784e69d87}SCA2 Solicitud Hist.fields.{26319114-e070-4ce3-83ee-95dfb6fbab5b}numPoliza',null),
'recordType!{c531595c-c3b5-454c-a355-8145e7e27e9a}SCA2 Solicitud.fields.{65f4378b-cf90-4761-b1d0-16ace177a82c}estadoSolicitud':index(fv!item,'recordType!{3af38605-67f3-4f9e-971c-7fd784e69d87}SCA2 Solicitud Hist.fields.{47bee02b-c64d-4853-ba1e-6e8b094283f8}estadoSolicitud',null),
'recordType!{c531595c-c3b5-454c-a355-8145e7e27e9a}SCA2 Solicitud.fields.{b32247b9-b752-4358-8764-f21df479a82a}interfazActiva':index(fv!item,'recordType!{3af38605-67f3-4f9e-971c-7fd784e69d87}SCA2 Solicitud Hist.fields.{3aa9d6df-4b99-4037-824b-453b37779f73}interfazActiva',null),
'recordType!{c531595c-c3b5-454c-a355-8145e7e27e9a}SCA2 Solicitud.fields.{074b8e94-466e-4e45-8fed-074610396bed}procesoActivo':index(fv!item,'recordType!{3af38605-67f3-4f9e-971c-7fd784e69d87}SCA2 Solicitud Hist.fields.{4272a33f-e815-4248-9cff-88b36ccc2ea6}procesoActivo',null),
'recordType!{c531595c-c3b5-454c-a355-8145e7e27e9a}SCA2 Solicitud.fields.{aeee7621-eaba-483d-b87c-e32730176d31}estadoTarea':index(fv!item,'recordType!{3af38605-67f3-4f9e-971c-7fd784e69d87}SCA2 Solicitud Hist.fields.{ad8b316f-6bb8-45d1-b141-b824d55a1964}estadoTarea',null),
'recordType!{c531595c-c3b5-454c-a355-8145e7e27e9a}SCA2 Solicitud.fields.{3f50e032-f5da-44d7-837c-29ed11f7064b}nodoRelanzar':index(fv!item,'recordType!{3af38605-67f3-4f9e-971c-7fd784e69d87}SCA2 Solicitud Hist.fields.{3e450a77-bdae-4c3d-b2c8-b59969e27c55}nodoRelanzar',null),
'recordType!{c531595c-c3b5-454c-a355-8145e7e27e9a}SCA2 Solicitud.fields.{fad83e30-ced2-4e14-8f03-0c240ead306c}error':index(fv!item,'recordType!{3af38605-67f3-4f9e-971c-7fd784e69d87}SCA2 Solicitud Hist.fields.{c3bd2dcf-af16-4d57-8b46-143491e67744}error',null),
'recordType!{c531595c-c3b5-454c-a355-8145e7e27e9a}SCA2 Solicitud.fields.{dc8d61d0-c1b8-49db-bba2-56d335cb89c5}prioridadTarea':index(fv!item,'recordType!{3af38605-67f3-4f9e-971c-7fd784e69d87}SCA2 Solicitud Hist.fields.{a541d665-be6e-48d0-af04-fbec5ccd594c}prioridadTarea',null),
'recordType!{c531595c-c3b5-454c-a355-8145e7e27e9a}SCA2 Solicitud.fields.{d7ef3591-6cc4-4094-9ebf-878665a93660}caducidadTarea':index(fv!item,'recordType!{3af38605-67f3-4f9e-971c-7fd784e69d87}SCA2 Solicitud Hist.fields.{fd844a43-02f0-4927-81b7-d1dc8dbbe8a8}caducidadTarea',null),
'recordType!{c531595c-c3b5-454c-a355-8145e7e27e9a}SCA2 Solicitud.fields.{6da95481-fa80-4768-9b86-2fae6259874e}nivelIntervencion':index(fv!item,'recordType!{3af38605-67f3-4f9e-971c-7fd784e69d87}SCA2 Solicitud Hist.fields.{2127cbed-7bdd-45d1-a9df-d8570d6949ae}nivelIntervencion',null),
'recordType!{c531595c-c3b5-454c-a355-8145e7e27e9a}SCA2 Solicitud.fields.{6117c6fa-c350-4877-b742-f11225ec3df0}fecInicioNivel':index(fv!item,'recordType!{3af38605-67f3-4f9e-971c-7fd784e69d87}SCA2 Solicitud Hist.fields.{8a94f4ab-7689-455e-9449-8348eee8bd6c}fecInicioNivel',null),
'recordType!{c531595c-c3b5-454c-a355-8145e7e27e9a}SCA2 Solicitud.fields.{138ed76e-bc1d-498e-a638-acef5440d937}fechaDietario':index(fv!item,'recordType!{3af38605-67f3-4f9e-971c-7fd784e69d87}SCA2 Solicitud Hist.fields.{ba60476c-81bd-426a-bb42-82610ee7d720}fechaDietario',null),
'recordType!{c531595c-c3b5-454c-a355-8145e7e27e9a}SCA2 Solicitud.fields.{db73fd3a-313e-428b-8c9a-7162787fc996}contadorPosponer':index(fv!item,'recordType!{3af38605-67f3-4f9e-971c-7fd784e69d87}SCA2 Solicitud Hist.fields.{860dfa47-82b8-4c6a-afc6-75f6e71017c3}contadorPosponer',null),
'recordType!{c531595c-c3b5-454c-a355-8145e7e27e9a}SCA2 Solicitud.fields.{0dd20f14-e41a-423d-b5a1-9901b88e2287}mecanizacionRealizada':index(fv!item,'recordType!{3af38605-67f3-4f9e-971c-7fd784e69d87}SCA2 Solicitud Hist.fields.{726b4f98-77ee-40ea-a3b9-4b1207d90603}mecanizacionRealizada',null),
'recordType!{c531595c-c3b5-454c-a355-8145e7e27e9a}SCA2 Solicitud.fields.{fb0a7dae-495d-49c1-b040-ddf38394fa60}tareaCapturada':index(fv!item,'recordType!{3af38605-67f3-4f9e-971c-7fd784e69d87}SCA2 Solicitud Hist.fields.{4aa153e1-86c6-4801-a6cd-e56e2fba2c49}tareaCapturada',null),
'recordType!{c531595c-c3b5-454c-a355-8145e7e27e9a}SCA2 Solicitud.fields.{dd94a46e-c889-419b-ba40-8f8283ef392f}argumentoPositivo':index(fv!item,'recordType!{3af38605-67f3-4f9e-971c-7fd784e69d87}SCA2 Solicitud Hist.fields.{b62b3b72-ad66-49c0-a871-621906d74d99}argumentoPositivo',null),
'recordType!{c531595c-c3b5-454c-a355-8145e7e27e9a}SCA2 Solicitud.fields.{46dfef27-b99b-495b-b839-e9fa869c3b8e}isPolizaPrra':index(fv!item,'recordType!{3af38605-67f3-4f9e-971c-7fd784e69d87}SCA2 Solicitud Hist.fields.{09d8a927-bc4e-4793-a8ed-450dbf7a24db}isPolizaPrra',null),
'recordType!{c531595c-c3b5-454c-a355-8145e7e27e9a}SCA2 Solicitud.fields.{ae9c1bac-069e-40a4-a0c0-0bc0d805892a}dueEnviado':index(fv!item,'recordType!{3af38605-67f3-4f9e-971c-7fd784e69d87}SCA2 Solicitud Hist.fields.{27d1d581-78b3-4ce4-a6e2-e2bf77cfeec8}dueEnviado',null),
'recordType!{c531595c-c3b5-454c-a355-8145e7e27e9a}SCA2 Solicitud.fields.{84d0c156-6f5c-4b94-a489-36d1c9394c38}transactionId':index(fv!item,'recordType!{3af38605-67f3-4f9e-971c-7fd784e69d87}SCA2 Solicitud Hist.fields.{105db679-d8cb-46da-bbd4-83dd1599c988}transactionId',null),
'recordType!{c531595c-c3b5-454c-a355-8145e7e27e9a}SCA2 Solicitud.fields.{425684ff-66e8-4c2a-a9dd-254a071d3ecd}grupoAsignacion':index(fv!item,'recordType!{3af38605-67f3-4f9e-971c-7fd784e69d87}SCA2 Solicitud Hist.fields.{c4fefe4d-d35b-429e-83e6-0596f6135375}grupoAsignacion',null),
'recordType!{c531595c-c3b5-454c-a355-8145e7e27e9a}SCA2 Solicitud.fields.{5d15e326-5905-49b6-a9f4-6e140c09d133}canal':index(fv!item,'recordType!{3af38605-67f3-4f9e-971c-7fd784e69d87}SCA2 Solicitud Hist.fields.{0c691a08-c072-4b58-a143-8317d56bb792}canal',null),
'recordType!{c531595c-c3b5-454c-a355-8145e7e27e9a}SCA2 Solicitud.fields.{8b32dc7a-4e4d-47e5-8903-59604b977405}idioma':index(fv!item,'recordType!{3af38605-67f3-4f9e-971c-7fd784e69d87}SCA2 Solicitud Hist.fields.{ca873221-119d-46b1-a3fd-071fa7e48280}idioma',null),
'recordType!{c531595c-c3b5-454c-a355-8145e7e27e9a}SCA2 Solicitud.fields.{be986745-0506-47e0-b66b-5cefbec9c442}idNegocio':index(fv!item,'recordType!{3af38605-67f3-4f9e-971c-7fd784e69d87}SCA2 Solicitud Hist.fields.{5aedbd61-65f8-4984-b148-ae278ec72e49}idNegocio',null),
'recordType!{c531595c-c3b5-454c-a355-8145e7e27e9a}SCA2 Solicitud.fields.{d6ef36c6-9cde-420b-b5b0-ee475bede827}rol':index(fv!item,'recordType!{3af38605-67f3-4f9e-971c-7fd784e69d87}SCA2 Solicitud Hist.fields.{35343d93-226f-4824-ba68-d74fdb65708a}rol',null),
'recordType!{c531595c-c3b5-454c-a355-8145e7e27e9a}SCA2 Solicitud.fields.{ed8367f4-e16c-41fc-88c3-da2cc19d6ef6}usuario':index(fv!item,'recordType!{3af38605-67f3-4f9e-971c-7fd784e69d87}SCA2 Solicitud Hist.fields.{0268c5ff-8ff1-4b52-9e07-0bd573b57bda}usuario',null),
'recordType!{c531595c-c3b5-454c-a355-8145e7e27e9a}SCA2 Solicitud.fields.{9d6f5168-2056-4295-957e-68ad26d6a2b9}origenPoliza':index(fv!item,'recordType!{3af38605-67f3-4f9e-971c-7fd784e69d87}SCA2 Solicitud Hist.fields.{e34b7809-e66a-4534-88e6-db2baa4abff9}origenPoliza',null),
'recordType!{c531595c-c3b5-454c-a355-8145e7e27e9a}SCA2 Solicitud.fields.{2242a3b0-3166-45d7-91fc-3082f21a1a34}lineaNegocio':index(fv!item,'recordType!{3af38605-67f3-4f9e-971c-7fd784e69d87}SCA2 Solicitud Hist.fields.{23a23967-1c4c-41d7-92aa-90f8d47d23d6}lineaNegocio',null),
'recordType!{c531595c-c3b5-454c-a355-8145e7e27e9a}SCA2 Solicitud.fields.{d32d5c9b-a039-4d69-806b-fee81ce5efa3}version':index(fv!item,'recordType!{3af38605-67f3-4f9e-971c-7fd784e69d87}SCA2 Solicitud Hist.fields.{f1e14a47-e5e5-4a43-80c7-7c87e25378ce}version',null),
'recordType!{c531595c-c3b5-454c-a355-8145e7e27e9a}SCA2 Solicitud.fields.{9bb58055-b089-4aa6-8943-b78a208d1b73}bloqueadoPor':index(fv!item,'recordType!{3af38605-67f3-4f9e-971c-7fd784e69d87}SCA2 Solicitud Hist.fields.{06f5e151-0521-4541-bda1-07081254bba2}bloqueadoPor',null),
'recordType!{c531595c-c3b5-454c-a355-8145e7e27e9a}SCA2 Solicitud.fields.{129dd70b-a733-40f0-ba25-da46ddf454af}bloqueadoHasta':index(fv!item,'recordType!{3af38605-67f3-4f9e-971c-7fd784e69d87}SCA2 Solicitud Hist.fields.{8de50f7e-2408-49ce-a0f3-3f5e2ed52fa2}bloqueadoHasta',null),
'recordType!{c531595c-c3b5-454c-a355-8145e7e27e9a}SCA2 Solicitud.fields.{2d136e05-3f57-41af-8032-6bc068152d14}createdBy':index(fv!item,'recordType!{3af38605-67f3-4f9e-971c-7fd784e69d87}SCA2 Solicitud Hist.fields.{a2caafc3-fdfe-422b-98f1-12e886dab901}createdBy',null),
'recordType!{c531595c-c3b5-454c-a355-8145e7e27e9a}SCA2 Solicitud.fields.{331a1fda-174e-4caf-976e-0e259856800f}createdAt':index(fv!item,'recordType!{3af38605-67f3-4f9e-971c-7fd784e69d87}SCA2 Solicitud Hist.fields.{d3f3bd95-d18d-49f6-bcaf-766f13109058}createdAt',null),
'recordType!{c531595c-c3b5-454c-a355-8145e7e27e9a}SCA2 Solicitud.fields.{41c5ec10-c74b-4893-8e96-ea45a27ec75b}modifiedBy':index(fv!item,'recordType!{3af38605-67f3-4f9e-971c-7fd784e69d87}SCA2 Solicitud Hist.fields.{e18faf83-7edb-4c2b-9780-a0f32f6262de}modifiedBy',null),
'recordType!{c531595c-c3b5-454c-a355-8145e7e27e9a}SCA2 Solicitud.fields.{022e0915-97a9-4742-b07f-1361765eee72}modifiedAt':index(fv!item,'recordType!{3af38605-67f3-4f9e-971c-7fd784e69d87}SCA2 Solicitud Hist.fields.{b566ab6b-ffb0-4804-b65a-d978ad2eec45}modifiedAt',null))))), a!queryRecordType(
                          recordType: 'recordType!{c531595c-c3b5-454c-a355-8145e7e27e9a}SCA2 Solicitud',
                          filters: a!queryLogicalExpression(
                            operator: "AND",
                            filters: {
                              a!queryFilter(
                                field: 'recordType!{c531595c-c3b5-454c-a355-8145e7e27e9a}SCA2 Solicitud.fields.{f2b6f90b-183b-493e-81c1-d1dd65a6cbd9}idSolicitud',
                                operator: "=",
                                value: ri!idSolicitud
                              )
                            }
                          ),
                          fields: {
                            'recordType!{c531595c-c3b5-454c-a355-8145e7e27e9a}SCA2 Solicitud.fields.{b32247b9-b752-4358-8764-f21df479a82a}interfazActiva',
                            'recordType!{c531595c-c3b5-454c-a355-8145e7e27e9a}SCA2 Solicitud.fields.{074b8e94-466e-4e45-8fed-074610396bed}procesoActivo',
                            'recordType!{c531595c-c3b5-454c-a355-8145e7e27e9a}SCA2 Solicitud.fields.{65f4378b-cf90-4761-b1d0-16ace177a82c}estadoSolicitud'
                          },
                          pagingInfo: a!pagingInfo(startIndex: 1, batchSize: 1),
                          fetchTotalCount: false
                        )),
                        "data",
                        {}
                      ),
                      1,
                      null
                    ),
                    local!sinDecidir: and(
                      a!isNullOrEmpty(local!tareaVerti),
                      tostring(
                        index(
                          local!solAhora,
                          'recordType!{c531595c-c3b5-454c-a355-8145e7e27e9a}SCA2 Solicitud.fields.{074b8e94-466e-4e45-8fed-074610396bed}procesoActivo',
                          null
                        )
                      ) = cons!SCA2_TXT_ACCION_MECANIZAR,
                      tostring(
                        index(
                          local!solAhora,
                          'recordType!{c531595c-c3b5-454c-a355-8145e7e27e9a}SCA2 Solicitud.fields.{65f4378b-cf90-4761-b1d0-16ace177a82c}estadoSolicitud',
                          null
                        )
                      ) = cons!SCA2_TXT_ESTADO_SOL_EN_ACCION,
                      not(local!esperaAgotada)
                    ),
                    if(
                      a!isNotNullOrEmpty(local!tareaVerti),
                      {
                        a!save(
                          local!idTareaTras,
                          index(
                            local!tareaVerti,
                            'recordType!{696285d3-cb21-4f27-adce-66354ebf2b89}SCA2 Tarea.fields.{82a6a3b4-5afe-4dd3-a7f3-46f806490910}id',
                            null
                          )
                        ),
                        a!save(local!pantallaTras, cons!SCA2_TXT_CONTACTO_VERTI),
                        a!save(local!comprobandoInduccion, false),
                        a!save(local!hecho, false),
                        a!save(local!anularPulsado, false)
                      },
                      if(
                        local!sinDecidir,
                        a!save(local!comprobandoInduccion, true),
                        {
                          a!save(ri!accionAbierta, false),
                          a!save(ri!tipoAccion, null),
                          a!save(ri!idTareaAccion, null),
                          a!save(local!hecho, false),
                          a!save(local!anularPulsado, false),
                          a!save(ri!idSolicitud, null),
                          a!save(local!pantallaTras, null),
                          a!save(local!idTareaTras, null)
                        }
                      )
                    )
                  ),
                  a!localVariables(
                    /* Consulta directa en el saveInto: local!tareaMecanizar se calculó antes del clic y el CMD (CompletarAccion → Decidir → CrearAccion) puede tardar unos segundos en crear la tarea MECANIZAR */
                    local!tareaMec: a!defaultValue(
                      local!tareaMecanizar,
                      index(
                        index(
                          if(local!esHistPiloto, a!localVariables(local!historicoPiloto:a!queryRecordType(
                            recordType: 'recordType!{236c22e1-f0fb-4186-b235-72c3397b5241}SCA2 Tarea Hist',
                            filters: a!queryLogicalExpression(
                              operator: "AND",
                              filters: {
                                a!queryFilter(
                                  field: 'recordType!{236c22e1-f0fb-4186-b235-72c3397b5241}SCA2 Tarea Hist.fields.{c266d3ba-4963-4d00-a167-66e46d87b0d0}idSolicitud',
                                  operator: "=",
                                  value: ri!idSolicitud
                                ),
                                a!queryFilter(
                                  field: 'recordType!{236c22e1-f0fb-4186-b235-72c3397b5241}SCA2 Tarea Hist.fields.{c6049978-a256-4618-9c15-8bf2257c5800}estado',
                                  operator: "=",
                                  value: cons!SCA2_TXT_ESTADO_TAREA_PENDIENTE
                                ),
                                a!queryFilter(
                                  field: 'recordType!{236c22e1-f0fb-4186-b235-72c3397b5241}SCA2 Tarea Hist.fields.{12fe3737-04f5-47c9-b4ed-d152ba2e42ee}tipo',
                                  operator: "starts with",
                                  value: cons!SCA2_TXT_ACCION_MECANIZAR
                                )
                              }
                            ),
                            pagingInfo: a!pagingInfo(
                              startIndex: 1,
                              batchSize: 1,
                              sort: a!sortInfo(
                                field: 'recordType!{236c22e1-f0fb-4186-b235-72c3397b5241}SCA2 Tarea Hist.fields.{f824d911-30eb-4329-a43b-3921fa3ab9eb}id',
                                ascending: false
                              )
                            )
                          ), a!update(local!historicoPiloto, "data", a!forEach(items:local!historicoPiloto.data, expression:'recordType!{696285d3-cb21-4f27-adce-66354ebf2b89}SCA2 Tarea'('recordType!{696285d3-cb21-4f27-adce-66354ebf2b89}SCA2 Tarea.fields.{82a6a3b4-5afe-4dd3-a7f3-46f806490910}id':index(fv!item,'recordType!{236c22e1-f0fb-4186-b235-72c3397b5241}SCA2 Tarea Hist.fields.{f824d911-30eb-4329-a43b-3921fa3ab9eb}id',null),
'recordType!{696285d3-cb21-4f27-adce-66354ebf2b89}SCA2 Tarea.fields.{32e5a534-ad1a-4f96-b824-41690f0aba43}idSolicitud':index(fv!item,'recordType!{236c22e1-f0fb-4186-b235-72c3397b5241}SCA2 Tarea Hist.fields.{c266d3ba-4963-4d00-a167-66e46d87b0d0}idSolicitud',null),
'recordType!{696285d3-cb21-4f27-adce-66354ebf2b89}SCA2 Tarea.fields.{dcf12abd-ff89-48aa-955b-9d099c4ff24a}numPoliza':index(fv!item,'recordType!{236c22e1-f0fb-4186-b235-72c3397b5241}SCA2 Tarea Hist.fields.{9a4022b9-c640-4610-a202-6e87f20014e4}numPoliza',null),
'recordType!{696285d3-cb21-4f27-adce-66354ebf2b89}SCA2 Tarea.fields.{892f047d-1737-4a64-9c7e-81e0ff00b563}nombreTarea':index(fv!item,'recordType!{236c22e1-f0fb-4186-b235-72c3397b5241}SCA2 Tarea Hist.fields.{cebc2e55-95fc-47d1-b92d-d7cca3b24bc5}nombreTarea',null),
'recordType!{696285d3-cb21-4f27-adce-66354ebf2b89}SCA2 Tarea.fields.{1a10cef3-4704-407c-8c2d-5ff372a15121}tipo':index(fv!item,'recordType!{236c22e1-f0fb-4186-b235-72c3397b5241}SCA2 Tarea Hist.fields.{12fe3737-04f5-47c9-b4ed-d152ba2e42ee}tipo',null),
'recordType!{696285d3-cb21-4f27-adce-66354ebf2b89}SCA2 Tarea.fields.{e7be363c-399e-48a5-9242-3b2a65680f0f}estado':index(fv!item,'recordType!{236c22e1-f0fb-4186-b235-72c3397b5241}SCA2 Tarea Hist.fields.{c6049978-a256-4618-9c15-8bf2257c5800}estado',null),
'recordType!{696285d3-cb21-4f27-adce-66354ebf2b89}SCA2 Tarea.fields.{b06d9250-9260-4788-87f1-041d09d9ac86}proceso':index(fv!item,'recordType!{236c22e1-f0fb-4186-b235-72c3397b5241}SCA2 Tarea Hist.fields.{5d6e1472-0a0b-4823-ab4f-845caeec94cd}proceso',null),
'recordType!{696285d3-cb21-4f27-adce-66354ebf2b89}SCA2 Tarea.fields.{d030a7c6-ad29-42ee-935f-f2b898834ae7}propietario':index(fv!item,'recordType!{236c22e1-f0fb-4186-b235-72c3397b5241}SCA2 Tarea Hist.fields.{e282162c-75a8-49d3-8275-f65774935c65}propietario',null),
'recordType!{696285d3-cb21-4f27-adce-66354ebf2b89}SCA2 Tarea.fields.{ca504656-ecb9-4d9a-9930-639d875198fb}asignadoA':index(fv!item,'recordType!{236c22e1-f0fb-4186-b235-72c3397b5241}SCA2 Tarea Hist.fields.{b342574d-bdcb-42e1-9a19-900e2c4ea7d1}asignadoA',null),
'recordType!{696285d3-cb21-4f27-adce-66354ebf2b89}SCA2 Tarea.fields.{07a5e61d-e9af-47dd-8e7d-293ce1ff7a00}grupo':index(fv!item,'recordType!{236c22e1-f0fb-4186-b235-72c3397b5241}SCA2 Tarea Hist.fields.{a8373f21-80cd-4778-a006-dcaf287296ad}grupo',null),
'recordType!{696285d3-cb21-4f27-adce-66354ebf2b89}SCA2 Tarea.fields.{1fdfaf95-abc2-47ce-b6bd-651b72d09bef}prioridad':index(fv!item,'recordType!{236c22e1-f0fb-4186-b235-72c3397b5241}SCA2 Tarea Hist.fields.{56245236-8556-43ca-8a9e-c6e80de1b38e}prioridad',null),
'recordType!{696285d3-cb21-4f27-adce-66354ebf2b89}SCA2 Tarea.fields.{b563186d-85c1-43ca-b9ec-74548e606e12}fechaCreacion':index(fv!item,'recordType!{236c22e1-f0fb-4186-b235-72c3397b5241}SCA2 Tarea Hist.fields.{57827ff0-bcbf-4f5d-99f2-1b4934160973}fechaCreacion',null),
'recordType!{696285d3-cb21-4f27-adce-66354ebf2b89}SCA2 Tarea.fields.{9630cc5f-a395-4247-9fa1-5eaf51984c08}fechaCaducidad':index(fv!item,'recordType!{236c22e1-f0fb-4186-b235-72c3397b5241}SCA2 Tarea Hist.fields.{a699907e-5197-4c27-9a3e-f08907edc876}fechaCaducidad',null),
'recordType!{696285d3-cb21-4f27-adce-66354ebf2b89}SCA2 Tarea.fields.{fbf2e73f-38cb-4db5-abf6-50d8b7392118}fechaCaptura':index(fv!item,'recordType!{236c22e1-f0fb-4186-b235-72c3397b5241}SCA2 Tarea Hist.fields.{710a8481-799d-46e4-90f3-2b51023a5837}fechaCaptura',null),
'recordType!{696285d3-cb21-4f27-adce-66354ebf2b89}SCA2 Tarea.fields.{ba1b2a33-3e00-4e18-96bf-d3cfd74f342b}fechaCierre':index(fv!item,'recordType!{236c22e1-f0fb-4186-b235-72c3397b5241}SCA2 Tarea Hist.fields.{137bf403-1043-47c9-97a2-2c6d03075ce2}fechaCierre',null),
'recordType!{696285d3-cb21-4f27-adce-66354ebf2b89}SCA2 Tarea.fields.{c2342291-e07f-457b-9f1b-311b528a9cc6}dueEnviado':index(fv!item,'recordType!{236c22e1-f0fb-4186-b235-72c3397b5241}SCA2 Tarea Hist.fields.{2df7f9f0-c75f-47c0-9779-21eb12981fa2}dueEnviado',null),
'recordType!{696285d3-cb21-4f27-adce-66354ebf2b89}SCA2 Tarea.fields.{90ecf1b6-4da4-477f-923b-d4ad9431fa98}tokenTarea':index(fv!item,'recordType!{236c22e1-f0fb-4186-b235-72c3397b5241}SCA2 Tarea Hist.fields.{831a7011-854f-4a90-8abe-544b7de8145c}tokenTarea',null))))), a!queryRecordType(
                            recordType: 'recordType!{696285d3-cb21-4f27-adce-66354ebf2b89}SCA2 Tarea',
                            filters: a!queryLogicalExpression(
                              operator: "AND",
                              filters: {
                                a!queryFilter(
                                  field: 'recordType!{696285d3-cb21-4f27-adce-66354ebf2b89}SCA2 Tarea.fields.{32e5a534-ad1a-4f96-b824-41690f0aba43}idSolicitud',
                                  operator: "=",
                                  value: ri!idSolicitud
                                ),
                                a!queryFilter(
                                  field: 'recordType!{696285d3-cb21-4f27-adce-66354ebf2b89}SCA2 Tarea.fields.{e7be363c-399e-48a5-9242-3b2a65680f0f}estado',
                                  operator: "=",
                                  value: cons!SCA2_TXT_ESTADO_TAREA_PENDIENTE
                                ),
                                a!queryFilter(
                                  field: 'recordType!{696285d3-cb21-4f27-adce-66354ebf2b89}SCA2 Tarea.fields.{1a10cef3-4704-407c-8c2d-5ff372a15121}tipo',
                                  operator: "starts with",
                                  value: cons!SCA2_TXT_ACCION_MECANIZAR
                                )
                              }
                            ),
                            pagingInfo: a!pagingInfo(
                              startIndex: 1,
                              batchSize: 1,
                              sort: a!sortInfo(
                                field: 'recordType!{696285d3-cb21-4f27-adce-66354ebf2b89}SCA2 Tarea.fields.{82a6a3b4-5afe-4dd3-a7f3-46f806490910}id',
                                ascending: false
                              )
                            )
                          )),
                          "data",
                          {}
                        ),
                        1,
                        null
                      )
                    ),
                    /* R29-A: lectura fresca de la siguiente tarea en el clic (local!tareaPendiente se sondea cada 30 s) */
                    local!sigT: a!defaultValue(
                      local!tareaPendiente,
                      if(
                        a!isNullOrEmpty(ri!idSolicitud),
                        null,
                        index(
                          index(
                            if(local!esHistPiloto, a!localVariables(local!historicoPiloto:a!queryRecordType(
                              recordType: 'recordType!{236c22e1-f0fb-4186-b235-72c3397b5241}SCA2 Tarea Hist',
                              filters: a!queryLogicalExpression(
                                operator: "AND",
                                filters: {
                                  a!queryFilter(
                                    field: 'recordType!{236c22e1-f0fb-4186-b235-72c3397b5241}SCA2 Tarea Hist.fields.{c266d3ba-4963-4d00-a167-66e46d87b0d0}idSolicitud',
                                    operator: "=",
                                    value: ri!idSolicitud
                                  ),
                                  a!queryFilter(
                                    field: 'recordType!{236c22e1-f0fb-4186-b235-72c3397b5241}SCA2 Tarea Hist.fields.{c6049978-a256-4618-9c15-8bf2257c5800}estado',
                                    operator: "=",
                                    value: cons!SCA2_TXT_ESTADO_TAREA_PENDIENTE
                                  ),
                                  a!queryFilter(
                                    field: 'recordType!{236c22e1-f0fb-4186-b235-72c3397b5241}SCA2 Tarea Hist.fields.{f824d911-30eb-4329-a43b-3921fa3ab9eb}id',
                                    operator: "<>",
                                    value: ri!idTareaAccion,
                                    applyWhen: a!isNotNullOrEmpty(ri!idTareaAccion)
                                  ),
                                  a!queryFilter(
                                    field: 'recordType!{236c22e1-f0fb-4186-b235-72c3397b5241}SCA2 Tarea Hist.fields.{f824d911-30eb-4329-a43b-3921fa3ab9eb}id',
                                    operator: "<>",
                                    value: local!idTareaTras,
                                    applyWhen: a!isNotNullOrEmpty(local!idTareaTras)
                                  ),
                                  a!queryFilter(
                                    field: 'recordType!{236c22e1-f0fb-4186-b235-72c3397b5241}SCA2 Tarea Hist.fields.{12fe3737-04f5-47c9-b4ed-d152ba2e42ee}tipo',
                                    operator: "<>",
                                    value: "INDUCCION"
                                  )
                                }
                              ),
                              fields: {
                                'recordType!{236c22e1-f0fb-4186-b235-72c3397b5241}SCA2 Tarea Hist.fields.{f824d911-30eb-4329-a43b-3921fa3ab9eb}id',
                                'recordType!{236c22e1-f0fb-4186-b235-72c3397b5241}SCA2 Tarea Hist.fields.{cebc2e55-95fc-47d1-b92d-d7cca3b24bc5}nombreTarea',
                                'recordType!{236c22e1-f0fb-4186-b235-72c3397b5241}SCA2 Tarea Hist.fields.{12fe3737-04f5-47c9-b4ed-d152ba2e42ee}tipo',
                                'recordType!{236c22e1-f0fb-4186-b235-72c3397b5241}SCA2 Tarea Hist.fields.{c6049978-a256-4618-9c15-8bf2257c5800}estado',
                                'recordType!{236c22e1-f0fb-4186-b235-72c3397b5241}SCA2 Tarea Hist.fields.{b342574d-bdcb-42e1-9a19-900e2c4ea7d1}asignadoA',
                                'recordType!{236c22e1-f0fb-4186-b235-72c3397b5241}SCA2 Tarea Hist.fields.{a8373f21-80cd-4778-a006-dcaf287296ad}grupo'
                              },
                              pagingInfo: a!pagingInfo(
                                startIndex: 1,
                                batchSize: 1,
                                sort: a!sortInfo(
                                  field: 'recordType!{236c22e1-f0fb-4186-b235-72c3397b5241}SCA2 Tarea Hist.fields.{f824d911-30eb-4329-a43b-3921fa3ab9eb}id',
                                  ascending: false
                                )
                              )
                            ), a!update(local!historicoPiloto, "data", a!forEach(items:local!historicoPiloto.data, expression:'recordType!{696285d3-cb21-4f27-adce-66354ebf2b89}SCA2 Tarea'('recordType!{696285d3-cb21-4f27-adce-66354ebf2b89}SCA2 Tarea.fields.{82a6a3b4-5afe-4dd3-a7f3-46f806490910}id':index(fv!item,'recordType!{236c22e1-f0fb-4186-b235-72c3397b5241}SCA2 Tarea Hist.fields.{f824d911-30eb-4329-a43b-3921fa3ab9eb}id',null),
'recordType!{696285d3-cb21-4f27-adce-66354ebf2b89}SCA2 Tarea.fields.{32e5a534-ad1a-4f96-b824-41690f0aba43}idSolicitud':index(fv!item,'recordType!{236c22e1-f0fb-4186-b235-72c3397b5241}SCA2 Tarea Hist.fields.{c266d3ba-4963-4d00-a167-66e46d87b0d0}idSolicitud',null),
'recordType!{696285d3-cb21-4f27-adce-66354ebf2b89}SCA2 Tarea.fields.{dcf12abd-ff89-48aa-955b-9d099c4ff24a}numPoliza':index(fv!item,'recordType!{236c22e1-f0fb-4186-b235-72c3397b5241}SCA2 Tarea Hist.fields.{9a4022b9-c640-4610-a202-6e87f20014e4}numPoliza',null),
'recordType!{696285d3-cb21-4f27-adce-66354ebf2b89}SCA2 Tarea.fields.{892f047d-1737-4a64-9c7e-81e0ff00b563}nombreTarea':index(fv!item,'recordType!{236c22e1-f0fb-4186-b235-72c3397b5241}SCA2 Tarea Hist.fields.{cebc2e55-95fc-47d1-b92d-d7cca3b24bc5}nombreTarea',null),
'recordType!{696285d3-cb21-4f27-adce-66354ebf2b89}SCA2 Tarea.fields.{1a10cef3-4704-407c-8c2d-5ff372a15121}tipo':index(fv!item,'recordType!{236c22e1-f0fb-4186-b235-72c3397b5241}SCA2 Tarea Hist.fields.{12fe3737-04f5-47c9-b4ed-d152ba2e42ee}tipo',null),
'recordType!{696285d3-cb21-4f27-adce-66354ebf2b89}SCA2 Tarea.fields.{e7be363c-399e-48a5-9242-3b2a65680f0f}estado':index(fv!item,'recordType!{236c22e1-f0fb-4186-b235-72c3397b5241}SCA2 Tarea Hist.fields.{c6049978-a256-4618-9c15-8bf2257c5800}estado',null),
'recordType!{696285d3-cb21-4f27-adce-66354ebf2b89}SCA2 Tarea.fields.{b06d9250-9260-4788-87f1-041d09d9ac86}proceso':index(fv!item,'recordType!{236c22e1-f0fb-4186-b235-72c3397b5241}SCA2 Tarea Hist.fields.{5d6e1472-0a0b-4823-ab4f-845caeec94cd}proceso',null),
'recordType!{696285d3-cb21-4f27-adce-66354ebf2b89}SCA2 Tarea.fields.{d030a7c6-ad29-42ee-935f-f2b898834ae7}propietario':index(fv!item,'recordType!{236c22e1-f0fb-4186-b235-72c3397b5241}SCA2 Tarea Hist.fields.{e282162c-75a8-49d3-8275-f65774935c65}propietario',null),
'recordType!{696285d3-cb21-4f27-adce-66354ebf2b89}SCA2 Tarea.fields.{ca504656-ecb9-4d9a-9930-639d875198fb}asignadoA':index(fv!item,'recordType!{236c22e1-f0fb-4186-b235-72c3397b5241}SCA2 Tarea Hist.fields.{b342574d-bdcb-42e1-9a19-900e2c4ea7d1}asignadoA',null),
'recordType!{696285d3-cb21-4f27-adce-66354ebf2b89}SCA2 Tarea.fields.{07a5e61d-e9af-47dd-8e7d-293ce1ff7a00}grupo':index(fv!item,'recordType!{236c22e1-f0fb-4186-b235-72c3397b5241}SCA2 Tarea Hist.fields.{a8373f21-80cd-4778-a006-dcaf287296ad}grupo',null),
'recordType!{696285d3-cb21-4f27-adce-66354ebf2b89}SCA2 Tarea.fields.{1fdfaf95-abc2-47ce-b6bd-651b72d09bef}prioridad':index(fv!item,'recordType!{236c22e1-f0fb-4186-b235-72c3397b5241}SCA2 Tarea Hist.fields.{56245236-8556-43ca-8a9e-c6e80de1b38e}prioridad',null),
'recordType!{696285d3-cb21-4f27-adce-66354ebf2b89}SCA2 Tarea.fields.{b563186d-85c1-43ca-b9ec-74548e606e12}fechaCreacion':index(fv!item,'recordType!{236c22e1-f0fb-4186-b235-72c3397b5241}SCA2 Tarea Hist.fields.{57827ff0-bcbf-4f5d-99f2-1b4934160973}fechaCreacion',null),
'recordType!{696285d3-cb21-4f27-adce-66354ebf2b89}SCA2 Tarea.fields.{9630cc5f-a395-4247-9fa1-5eaf51984c08}fechaCaducidad':index(fv!item,'recordType!{236c22e1-f0fb-4186-b235-72c3397b5241}SCA2 Tarea Hist.fields.{a699907e-5197-4c27-9a3e-f08907edc876}fechaCaducidad',null),
'recordType!{696285d3-cb21-4f27-adce-66354ebf2b89}SCA2 Tarea.fields.{fbf2e73f-38cb-4db5-abf6-50d8b7392118}fechaCaptura':index(fv!item,'recordType!{236c22e1-f0fb-4186-b235-72c3397b5241}SCA2 Tarea Hist.fields.{710a8481-799d-46e4-90f3-2b51023a5837}fechaCaptura',null),
'recordType!{696285d3-cb21-4f27-adce-66354ebf2b89}SCA2 Tarea.fields.{ba1b2a33-3e00-4e18-96bf-d3cfd74f342b}fechaCierre':index(fv!item,'recordType!{236c22e1-f0fb-4186-b235-72c3397b5241}SCA2 Tarea Hist.fields.{137bf403-1043-47c9-97a2-2c6d03075ce2}fechaCierre',null),
'recordType!{696285d3-cb21-4f27-adce-66354ebf2b89}SCA2 Tarea.fields.{c2342291-e07f-457b-9f1b-311b528a9cc6}dueEnviado':index(fv!item,'recordType!{236c22e1-f0fb-4186-b235-72c3397b5241}SCA2 Tarea Hist.fields.{2df7f9f0-c75f-47c0-9779-21eb12981fa2}dueEnviado',null),
'recordType!{696285d3-cb21-4f27-adce-66354ebf2b89}SCA2 Tarea.fields.{90ecf1b6-4da4-477f-923b-d4ad9431fa98}tokenTarea':index(fv!item,'recordType!{236c22e1-f0fb-4186-b235-72c3397b5241}SCA2 Tarea Hist.fields.{831a7011-854f-4a90-8abe-544b7de8145c}tokenTarea',null))))), a!queryRecordType(
                              recordType: 'recordType!{696285d3-cb21-4f27-adce-66354ebf2b89}SCA2 Tarea',
                              filters: a!queryLogicalExpression(
                                operator: "AND",
                                filters: {
                                  a!queryFilter(
                                    field: 'recordType!{696285d3-cb21-4f27-adce-66354ebf2b89}SCA2 Tarea.fields.{32e5a534-ad1a-4f96-b824-41690f0aba43}idSolicitud',
                                    operator: "=",
                                    value: ri!idSolicitud
                                  ),
                                  a!queryFilter(
                                    field: 'recordType!{696285d3-cb21-4f27-adce-66354ebf2b89}SCA2 Tarea.fields.{e7be363c-399e-48a5-9242-3b2a65680f0f}estado',
                                    operator: "=",
                                    value: cons!SCA2_TXT_ESTADO_TAREA_PENDIENTE
                                  ),
                                  a!queryFilter(
                                    field: 'recordType!{696285d3-cb21-4f27-adce-66354ebf2b89}SCA2 Tarea.fields.{82a6a3b4-5afe-4dd3-a7f3-46f806490910}id',
                                    operator: "<>",
                                    value: ri!idTareaAccion,
                                    applyWhen: a!isNotNullOrEmpty(ri!idTareaAccion)
                                  ),
                                  a!queryFilter(
                                    field: 'recordType!{696285d3-cb21-4f27-adce-66354ebf2b89}SCA2 Tarea.fields.{82a6a3b4-5afe-4dd3-a7f3-46f806490910}id',
                                    operator: "<>",
                                    value: local!idTareaTras,
                                    applyWhen: a!isNotNullOrEmpty(local!idTareaTras)
                                  ),
                                  a!queryFilter(
                                    field: 'recordType!{696285d3-cb21-4f27-adce-66354ebf2b89}SCA2 Tarea.fields.{1a10cef3-4704-407c-8c2d-5ff372a15121}tipo',
                                    operator: "<>",
                                    value: "INDUCCION"
                                  )
                                }
                              ),
                              fields: {
                                'recordType!{696285d3-cb21-4f27-adce-66354ebf2b89}SCA2 Tarea.fields.{82a6a3b4-5afe-4dd3-a7f3-46f806490910}id',
                                'recordType!{696285d3-cb21-4f27-adce-66354ebf2b89}SCA2 Tarea.fields.{892f047d-1737-4a64-9c7e-81e0ff00b563}nombreTarea',
                                'recordType!{696285d3-cb21-4f27-adce-66354ebf2b89}SCA2 Tarea.fields.{1a10cef3-4704-407c-8c2d-5ff372a15121}tipo',
                                'recordType!{696285d3-cb21-4f27-adce-66354ebf2b89}SCA2 Tarea.fields.{e7be363c-399e-48a5-9242-3b2a65680f0f}estado',
                                'recordType!{696285d3-cb21-4f27-adce-66354ebf2b89}SCA2 Tarea.fields.{ca504656-ecb9-4d9a-9930-639d875198fb}asignadoA',
                                'recordType!{696285d3-cb21-4f27-adce-66354ebf2b89}SCA2 Tarea.fields.{07a5e61d-e9af-47dd-8e7d-293ce1ff7a00}grupo'
                              },
                              pagingInfo: a!pagingInfo(
                                startIndex: 1,
                                batchSize: 1,
                                sort: a!sortInfo(
                                  field: 'recordType!{696285d3-cb21-4f27-adce-66354ebf2b89}SCA2 Tarea.fields.{82a6a3b4-5afe-4dd3-a7f3-46f806490910}id',
                                  ascending: false
                                )
                              )
                            )),
                            "data",
                            {}
                          ),
                          1,
                          null
                        )
                      )
                    ),
                    local!sigTTipo: upper(
                      a!defaultValue(
                        tostring(
                          index(
                            local!sigT,
                            'recordType!{696285d3-cb21-4f27-adce-66354ebf2b89}SCA2 Tarea.fields.{1a10cef3-4704-407c-8c2d-5ff372a15121}tipo',
                            null
                          )
                        ),
                        ""
                      )
                    ),
                    local!sigTPantalla: if(
                      search("NIVEL", local!sigTTipo) > 0,
                      "",
                      if(
                        left(local!sigTTipo, 6) = "CONTRA",
                        cons!SCA2_TXT_ACCION_CONTRA_ANULAR,
                        if(
                          left(local!sigTTipo, 9) = cons!SCA2_TXT_ACCION_MECANIZAR,
                          "MECANIZACION",
                          if(
                            local!sigTTipo = cons!SCA2_TXT_CONTACTO_VERTI,
                            cons!SCA2_TXT_CONTACTO_VERTI,
                            if(
                              left(local!sigTTipo, 3) = "ACC",
                              "ACC ADM",
                              if(
                                left(local!sigTTipo, 12) = cons!SCA2_TXT_ACCION_AUTORIZACION,
                                cons!SCA2_TXT_ACCION_AUTORIZACION,
                                ""
                              )
                            )
                          )
                        )
                      )
                    ),
                    local!sigTEsMia: upper(
                      a!defaultValue(
                        tostring(
                          index(
                            local!sigT,
                            'recordType!{696285d3-cb21-4f27-adce-66354ebf2b89}SCA2 Tarea.fields.{ca504656-ecb9-4d9a-9930-639d875198fb}asignadoA',
                            null
                          )
                        ),
                        ""
                      )
                    ) = upper(tostring(loggedInUser())),
                    if(
                      a!isNotNullOrEmpty(local!tareaMec),
                      {
                        a!save(
                          local!idTareaTras,
                          index(
                            local!tareaMec,
                            'recordType!{696285d3-cb21-4f27-adce-66354ebf2b89}SCA2 Tarea.fields.{82a6a3b4-5afe-4dd3-a7f3-46f806490910}id',
                            null
                          )
                        ),
                        a!save(local!pantallaTras, "MECANIZACION"),
                        a!save(local!hecho, false)
                      },
                      if(
                        and(
                          a!isNotNullOrEmpty(local!sigT),
                          /* R45-C C2: la Gestión Verti/Vencimiento que sigue a la CA se abre aquí si es mía o está sin asignar (grupo SCA2); nunca la asignada a otro usuario */
                          or(local!sigTEsMia, and(local!sigTTipo = cons!SCA2_TXT_CONTACTO_VERTI, a!isNullOrEmpty(index(local!sigT, 'recordType!{696285d3-cb21-4f27-adce-66354ebf2b89}SCA2 Tarea.fields.{ca504656-ecb9-4d9a-9930-639d875198fb}asignadoA', null)))),
                          local!sigTPantalla <> ""
                        ),
                        /* siguiente tarea del usuario (p. ej. Gestión Verti/Vencimiento tras la CA negativa): se abre aquí, sin buscador */
                        {
                          a!save(
                            local!idTareaTras,
                            index(
                              local!sigT,
                              'recordType!{696285d3-cb21-4f27-adce-66354ebf2b89}SCA2 Tarea.fields.{82a6a3b4-5afe-4dd3-a7f3-46f806490910}id',
                              null
                            )
                          ),
                          a!save(local!pantallaTras, local!sigTPantalla),
                          a!save(local!hecho, false)
                        },
                        if(
                          a!isNotNullOrEmpty(local!sigT),
                          /* siguiente tarea de otro usuario/grupo o de nivel > 1: Detalle de la solicitud (no buscador) */
                          {
                            a!save(ri!accionAbierta, false),
                            a!save(ri!tipoAccion, null),
                            a!save(ri!idTareaAccion, null),
                            a!save(local!hecho, false),
                            a!save(local!pantallaTras, null),
                            a!save(local!idTareaTras, null)
                          },
                          if(
                            or(
                              local!accionEnCurso,
                              local!esperandoDecision,
                              and(
                                local!caNegativa,
                                not(local!decisionSinMecanizar)
                              )
                            ),
                            {},
                            {
                              a!save(ri!accionAbierta, false),
                              a!save(ri!tipoAccion, null),
                              a!save(ri!idTareaAccion, null),
                              a!save(local!hecho, false),
                              a!save(ri!idSolicitud, null)
                            }
                          )
                        )
                      )
                    )
                  )
                )
              ),
              /* En MECANIZACION el botón decide entre inducción Verti (misma cadena) y buscador */
              showWhen: or(
                local!pantallaActual = "MECANIZACION",
                not(local!decisionSinMecanizar),
                a!isNotNullOrEmpty(local!tareaPendiente)
              )
            ),
            a!columnsLayout(
              columns: {
                a!columnLayout(),
                a!columnLayout(
                  width: "NARROW",
                  contents: {
                    a!cardLayout(
                      contents: a!richTextDisplayField(
                        labelPosition: "COLLAPSED",
                        value: a!richTextItem(
                          text: "ACEPTAR",
                          color: cons!SCA2_VAL_COLOR_BLANCO,
                          style: "STRONG"
                        ),
                        align: "CENTER"
                      ),
                      link: a!safeLink(
                        uri: a!urlForSite(
                          sitePage: 'site!{bb62c468-0f71-4985-980a-6db65a9dc1f5}SCA2 Anulaciones.pages.{ee42d0ad-aae1-442e-be8e-3e954e6a193d}buscador'
                        ),
                        openLinkIn: "SAME_TAB"
                      ),
                      style: cons!SCA2_VAL_COLOR_ROJO,
                      showBorder: false,
                      padding: "STANDARD",
                      accessibilityText: "Aceptar"
                    )
                  }
                )
              },
              showWhen: and(
                local!pantallaActual <> "MECANIZACION",
                local!decisionSinMecanizar,
                a!isNullOrEmpty(local!tareaPendiente)
              )
            )
          },
          style: "TRANSPARENT",
          marginAbove: "EVEN_MORE"
        ),
        /* tipo escrito = procesoActivo (SCA_TXT_ACCIONES); normalizar a pantalla */
        a!localVariables(
          local!pantalla: local!pantallaActual,
          a!match(
            value: local!pantalla,
            equals: cons!SCA2_TXT_ACCION_AUTORIZACION,
            then: rule!SCA2_AnulacionFueraNormaPrincipal(
              idSolicitud: ri!idSolicitud,
              idTarea: a!defaultValue(local!idTareaTras, ri!idTareaAccion),
              onCompletar: local!hecho
            ),
            equals: "ACC ADM",
            then: rule!SCA2_AccionesAdministrativasPrincipal(
              idSolicitud: ri!idSolicitud,
              idTarea: a!defaultValue(local!idTareaTras, ri!idTareaAccion),
              onCompletar: local!hecho
            ),
            equals: cons!SCA2_TXT_ACCION_CONTRA_ANULAR,
            then: rule!SCA2_ContraAnulacionPrincipal(
              idSolicitud: ri!idSolicitud,
              idTarea: a!defaultValue(local!idTareaTras, ri!idTareaAccion),
              onCompletar: local!hecho,
              /* Paridad SCA: el cierre positivo vuelve directamente al buscador */
              onVolver: {
                a!save(ri!accionAbierta, false),
                a!save(ri!tipoAccion, null),
                a!save(ri!idTareaAccion, null),
                a!save(local!hecho, false),
                a!save(ri!idSolicitud, null)
              }
            ),
            equals: "MECANIZACION",
            then: rule!SCA2_MecanizacionPrincipal(
              idSolicitud: ri!idSolicitud,
              idTarea: a!defaultValue(local!idTareaTras, ri!idTareaAccion),
              onCompletar: local!hecho
            ),
            equals: cons!SCA2_TXT_CONTACTO_VERTI,
            then: rule!SCA2_VertiVencimientoPrincipal(
              idSolicitud: ri!idSolicitud,
              idTarea: a!defaultValue(local!idTareaTras, ri!idTareaAccion),
              onCompletar: local!hecho
            ),
            /* Componente externo CMP Inducir Cliente Completo: sus formularios son tareas Appian asignadas al usuario que pulsó ANULAR PÓLIZA; se completan desde las tareas de Appian y la mecanización de SCA2 continúa al terminar */
            equals: "INDUCCION",
            then: a!localVariables(
              local!refrescarCmp: 0,
              /* La tarea SCA2 se relee cada 30 s (y con ACTUALIZAR) hasta que el nodo 333 de CMD Mecanizar la marca COMPLETADA al volver del componente */
              local!tarea: a!refreshVariable(
                value: index(
                  index(
                    if(local!esHistPiloto, a!localVariables(local!historicoPiloto:a!queryRecordType(
                      recordType: 'recordType!{236c22e1-f0fb-4186-b235-72c3397b5241}SCA2 Tarea Hist',
                      fields: {
                        'recordType!{236c22e1-f0fb-4186-b235-72c3397b5241}SCA2 Tarea Hist.fields.{c6049978-a256-4618-9c15-8bf2257c5800}estado',
                        'recordType!{236c22e1-f0fb-4186-b235-72c3397b5241}SCA2 Tarea Hist.fields.{137bf403-1043-47c9-97a2-2c6d03075ce2}fechaCierre',
                        'recordType!{236c22e1-f0fb-4186-b235-72c3397b5241}SCA2 Tarea Hist.fields.{b342574d-bdcb-42e1-9a19-900e2c4ea7d1}asignadoA',
                        'recordType!{236c22e1-f0fb-4186-b235-72c3397b5241}SCA2 Tarea Hist.fields.{57827ff0-bcbf-4f5d-99f2-1b4934160973}fechaCreacion'
                      },
                      filters: a!queryFilter(
                        field: 'recordType!{236c22e1-f0fb-4186-b235-72c3397b5241}SCA2 Tarea Hist.fields.{f824d911-30eb-4329-a43b-3921fa3ab9eb}id',
                        operator: "=",
                        value: tointeger(ri!idTareaAccion)
                      ),
                      pagingInfo: a!pagingInfo(startIndex: 1, batchSize: 1),
                      fetchTotalCount: false
                    ), a!update(local!historicoPiloto, "data", a!forEach(items:local!historicoPiloto.data, expression:'recordType!{696285d3-cb21-4f27-adce-66354ebf2b89}SCA2 Tarea'('recordType!{696285d3-cb21-4f27-adce-66354ebf2b89}SCA2 Tarea.fields.{82a6a3b4-5afe-4dd3-a7f3-46f806490910}id':index(fv!item,'recordType!{236c22e1-f0fb-4186-b235-72c3397b5241}SCA2 Tarea Hist.fields.{f824d911-30eb-4329-a43b-3921fa3ab9eb}id',null),
'recordType!{696285d3-cb21-4f27-adce-66354ebf2b89}SCA2 Tarea.fields.{32e5a534-ad1a-4f96-b824-41690f0aba43}idSolicitud':index(fv!item,'recordType!{236c22e1-f0fb-4186-b235-72c3397b5241}SCA2 Tarea Hist.fields.{c266d3ba-4963-4d00-a167-66e46d87b0d0}idSolicitud',null),
'recordType!{696285d3-cb21-4f27-adce-66354ebf2b89}SCA2 Tarea.fields.{dcf12abd-ff89-48aa-955b-9d099c4ff24a}numPoliza':index(fv!item,'recordType!{236c22e1-f0fb-4186-b235-72c3397b5241}SCA2 Tarea Hist.fields.{9a4022b9-c640-4610-a202-6e87f20014e4}numPoliza',null),
'recordType!{696285d3-cb21-4f27-adce-66354ebf2b89}SCA2 Tarea.fields.{892f047d-1737-4a64-9c7e-81e0ff00b563}nombreTarea':index(fv!item,'recordType!{236c22e1-f0fb-4186-b235-72c3397b5241}SCA2 Tarea Hist.fields.{cebc2e55-95fc-47d1-b92d-d7cca3b24bc5}nombreTarea',null),
'recordType!{696285d3-cb21-4f27-adce-66354ebf2b89}SCA2 Tarea.fields.{1a10cef3-4704-407c-8c2d-5ff372a15121}tipo':index(fv!item,'recordType!{236c22e1-f0fb-4186-b235-72c3397b5241}SCA2 Tarea Hist.fields.{12fe3737-04f5-47c9-b4ed-d152ba2e42ee}tipo',null),
'recordType!{696285d3-cb21-4f27-adce-66354ebf2b89}SCA2 Tarea.fields.{e7be363c-399e-48a5-9242-3b2a65680f0f}estado':index(fv!item,'recordType!{236c22e1-f0fb-4186-b235-72c3397b5241}SCA2 Tarea Hist.fields.{c6049978-a256-4618-9c15-8bf2257c5800}estado',null),
'recordType!{696285d3-cb21-4f27-adce-66354ebf2b89}SCA2 Tarea.fields.{b06d9250-9260-4788-87f1-041d09d9ac86}proceso':index(fv!item,'recordType!{236c22e1-f0fb-4186-b235-72c3397b5241}SCA2 Tarea Hist.fields.{5d6e1472-0a0b-4823-ab4f-845caeec94cd}proceso',null),
'recordType!{696285d3-cb21-4f27-adce-66354ebf2b89}SCA2 Tarea.fields.{d030a7c6-ad29-42ee-935f-f2b898834ae7}propietario':index(fv!item,'recordType!{236c22e1-f0fb-4186-b235-72c3397b5241}SCA2 Tarea Hist.fields.{e282162c-75a8-49d3-8275-f65774935c65}propietario',null),
'recordType!{696285d3-cb21-4f27-adce-66354ebf2b89}SCA2 Tarea.fields.{ca504656-ecb9-4d9a-9930-639d875198fb}asignadoA':index(fv!item,'recordType!{236c22e1-f0fb-4186-b235-72c3397b5241}SCA2 Tarea Hist.fields.{b342574d-bdcb-42e1-9a19-900e2c4ea7d1}asignadoA',null),
'recordType!{696285d3-cb21-4f27-adce-66354ebf2b89}SCA2 Tarea.fields.{07a5e61d-e9af-47dd-8e7d-293ce1ff7a00}grupo':index(fv!item,'recordType!{236c22e1-f0fb-4186-b235-72c3397b5241}SCA2 Tarea Hist.fields.{a8373f21-80cd-4778-a006-dcaf287296ad}grupo',null),
'recordType!{696285d3-cb21-4f27-adce-66354ebf2b89}SCA2 Tarea.fields.{1fdfaf95-abc2-47ce-b6bd-651b72d09bef}prioridad':index(fv!item,'recordType!{236c22e1-f0fb-4186-b235-72c3397b5241}SCA2 Tarea Hist.fields.{56245236-8556-43ca-8a9e-c6e80de1b38e}prioridad',null),
'recordType!{696285d3-cb21-4f27-adce-66354ebf2b89}SCA2 Tarea.fields.{b563186d-85c1-43ca-b9ec-74548e606e12}fechaCreacion':index(fv!item,'recordType!{236c22e1-f0fb-4186-b235-72c3397b5241}SCA2 Tarea Hist.fields.{57827ff0-bcbf-4f5d-99f2-1b4934160973}fechaCreacion',null),
'recordType!{696285d3-cb21-4f27-adce-66354ebf2b89}SCA2 Tarea.fields.{9630cc5f-a395-4247-9fa1-5eaf51984c08}fechaCaducidad':index(fv!item,'recordType!{236c22e1-f0fb-4186-b235-72c3397b5241}SCA2 Tarea Hist.fields.{a699907e-5197-4c27-9a3e-f08907edc876}fechaCaducidad',null),
'recordType!{696285d3-cb21-4f27-adce-66354ebf2b89}SCA2 Tarea.fields.{fbf2e73f-38cb-4db5-abf6-50d8b7392118}fechaCaptura':index(fv!item,'recordType!{236c22e1-f0fb-4186-b235-72c3397b5241}SCA2 Tarea Hist.fields.{710a8481-799d-46e4-90f3-2b51023a5837}fechaCaptura',null),
'recordType!{696285d3-cb21-4f27-adce-66354ebf2b89}SCA2 Tarea.fields.{ba1b2a33-3e00-4e18-96bf-d3cfd74f342b}fechaCierre':index(fv!item,'recordType!{236c22e1-f0fb-4186-b235-72c3397b5241}SCA2 Tarea Hist.fields.{137bf403-1043-47c9-97a2-2c6d03075ce2}fechaCierre',null),
'recordType!{696285d3-cb21-4f27-adce-66354ebf2b89}SCA2 Tarea.fields.{c2342291-e07f-457b-9f1b-311b528a9cc6}dueEnviado':index(fv!item,'recordType!{236c22e1-f0fb-4186-b235-72c3397b5241}SCA2 Tarea Hist.fields.{2df7f9f0-c75f-47c0-9779-21eb12981fa2}dueEnviado',null),
'recordType!{696285d3-cb21-4f27-adce-66354ebf2b89}SCA2 Tarea.fields.{90ecf1b6-4da4-477f-923b-d4ad9431fa98}tokenTarea':index(fv!item,'recordType!{236c22e1-f0fb-4186-b235-72c3397b5241}SCA2 Tarea Hist.fields.{831a7011-854f-4a90-8abe-544b7de8145c}tokenTarea',null))))), a!queryRecordType(
                      recordType: 'recordType!{696285d3-cb21-4f27-adce-66354ebf2b89}SCA2 Tarea',
                      fields: {
                        'recordType!{696285d3-cb21-4f27-adce-66354ebf2b89}SCA2 Tarea.fields.{e7be363c-399e-48a5-9242-3b2a65680f0f}estado',
                        'recordType!{696285d3-cb21-4f27-adce-66354ebf2b89}SCA2 Tarea.fields.{ba1b2a33-3e00-4e18-96bf-d3cfd74f342b}fechaCierre',
                        'recordType!{696285d3-cb21-4f27-adce-66354ebf2b89}SCA2 Tarea.fields.{ca504656-ecb9-4d9a-9930-639d875198fb}asignadoA',
                        'recordType!{696285d3-cb21-4f27-adce-66354ebf2b89}SCA2 Tarea.fields.{b563186d-85c1-43ca-b9ec-74548e606e12}fechaCreacion'
                      },
                      filters: a!queryFilter(
                        field: 'recordType!{696285d3-cb21-4f27-adce-66354ebf2b89}SCA2 Tarea.fields.{82a6a3b4-5afe-4dd3-a7f3-46f806490910}id',
                        operator: "=",
                        value: tointeger(ri!idTareaAccion)
                      ),
                      pagingInfo: a!pagingInfo(startIndex: 1, batchSize: 1),
                      fetchTotalCount: false
                    )),
                    "data",
                    {}
                  ),
                  1,
                  null
                ),
                refreshOnVarChange: local!refrescarCmp,
                refreshInterval: cons!SCA2_VAL_ESPERA_DECISION_SONDEO_SEGUNDOS / 60
              ),
              local!completada: tostring(
                index(
                  local!tarea,
                  'recordType!{696285d3-cb21-4f27-adce-66354ebf2b89}SCA2 Tarea.fields.{e7be363c-399e-48a5-9242-3b2a65680f0f}estado',
                  ""
                )
              ) = cons!SCA2_TXT_ESTADO_TAREA_COMPLETADA,
              /* Tarea Appian activa del componente (CMP Fase 1/2) asignada al usuario; se abre dentro del site con a!processTaskLink */
              local!tareaCmp: a!refreshVariable(
                value: if(
                  local!completada,
                  null,
                  rule!SCA2_obtenerTareaInduccion(
                    usuario: user(loggedInUser(), "username"),
                    fechaDesde: if(
                      a!isNullOrEmpty(
                        index(
                          local!tarea,
                          'recordType!{696285d3-cb21-4f27-adce-66354ebf2b89}SCA2 Tarea.fields.{b563186d-85c1-43ca-b9ec-74548e606e12}fechaCreacion',
                          null
                        )
                      ),
                      null,
                      index(
                        local!tarea,
                        'recordType!{696285d3-cb21-4f27-adce-66354ebf2b89}SCA2 Tarea.fields.{b563186d-85c1-43ca-b9ec-74548e606e12}fechaCreacion',
                        null
                      ) - intervalds(3, 0, 0)
                    ),
                    idCliente: null
                  )
                ),
                refreshOnVarChange: { local!refrescarCmp, local!completada },
                refreshInterval: if(local!completada, null, cons!SCA2_VAL_ESPERA_DECISION_SONDEO_SEGUNDOS / 60)
              ),
              a!cardLayout(
                contents: {
                  a!richTextDisplayField(
                    labelPosition: "COLLAPSED",
                    value: {
                      a!richTextItem(
                        text: "Inducción Verti / Vencimiento (componente de inducción de cliente)",
                        style: "STRONG"
                      ),
                      char(10),
                      if(
                        local!completada,
                        a!richTextItem(
                          text: "Componente completado el " & text(
                            index(
                              local!tarea,
                              'recordType!{696285d3-cb21-4f27-adce-66354ebf2b89}SCA2 Tarea.fields.{ba1b2a33-3e00-4e18-96bf-d3cfd74f342b}fechaCierre',
                              null
                            ),
                            "dd/MM/yyyy HH:mm"
                          ) & ". La mecanización de SCA2 ha continuado.",
                          color: cons!SCA2_VAL_COLOR_VERDE
                        ),
                        a!richTextItem(
                          text: "El componente está pendiente de completar por " & a!defaultValue(
                            tostring(
                              index(
                                local!tarea,
                                'recordType!{696285d3-cb21-4f27-adce-66354ebf2b89}SCA2 Tarea.fields.{ca504656-ecb9-4d9a-9930-639d875198fb}asignadoA',
                                null
                              )
                            ),
                            "el usuario que mecanizó"
                          ) & ". Complete sus pantallas desde esta misma página; la mecanización de SCA2 continuará automáticamente al terminarlo.",
                          color: cons!SCA2_VAL_COLOR_ROJO
                        )
                      )
                    }
                  ),
                  if(
                    local!completada,
                    {},
                    if(
                      a!isNullOrEmpty(local!tareaCmp),
                      a!richTextDisplayField(
                        labelPosition: "COLLAPSED",
                        value: a!richTextItem(
                          text: "No tiene en este momento ninguna pantalla del componente pendiente (puede estar generándose o asignada a otro usuario). Pulse ACTUALIZAR para volver a comprobarlo.",
                          color: "SECONDARY"
                        )
                      ),
                      a!linkField(
                        labelPosition: "COLLAPSED",
                        links: a!processTaskLink(
                          label: "Completar el componente ahora: " & a!defaultValue(index(local!tareaCmp, "nombre", ""), ""),
                          task: index(local!tareaCmp, "taskId", null)
                        )
                      )
                    )
                  ),
                  a!buttonArrayLayout(
                    align: "START",
                    buttons: {
                      a!buttonWidget(
                        label: "VOLVER",
                        style: "OUTLINE",
                        saveInto: {
                          a!save(ri!accionAbierta, false),
                          a!save(ri!tipoAccion, null)
                        }
                      ),
                      a!buttonWidget(
                        label: "ACTUALIZAR",
                        style: "OUTLINE",
                        showWhen: not(local!completada),
                        saveInto: a!save(
                          local!refrescarCmp,
                          local!refrescarCmp + 1
                        )
                      )
                    }
                  )
                }
              )
            ),
            default: a!richTextDisplayField(
              labelPosition: "COLLAPSED",
              value: a!richTextItem(
                text: "Tipo de tarea sin pantalla asociada: " & ri!tipoAccion,
                color: cons!SCA2_VAL_COLOR_ROJO
              )
            )
          )
        )
      )
    },
    if(
      local!hecho,
      a!richTextDisplayField(
        label: "Tareas",
        value: a!richTextItem(
          text: "Acción registrada. Vuelva a consultar la solicitud para ver el estado actualizado.",
          color: cons!SCA2_VAL_COLOR_VERDE
        )
      ),
      a!sectionLayout(
        label: "Tareas",
        contents: {
          a!gridField_25r3(
            labelPosition: "COLLAPSED",
            label: "grid",
            data: index(local!q, "data", {}),
            columns: {
              a!gridColumn(
                label: "Tarea",
                value: index(
                  fv!row,
                  'recordType!{696285d3-cb21-4f27-adce-66354ebf2b89}SCA2 Tarea.fields.{892f047d-1737-4a64-9c7e-81e0ff00b563}nombreTarea',
                  null
                )
              ),
              a!gridColumn(
                label: "Tipo",
                value: rule!SCA2_D_TiposGestiones(
                  index(
                    fv!row,
                    'recordType!{696285d3-cb21-4f27-adce-66354ebf2b89}SCA2 Tarea.fields.{1a10cef3-4704-407c-8c2d-5ff372a15121}tipo',
                    null
                  )
                )
              ),
              a!gridColumn(
                label: "Estado",
                value: a!tagField(
                  tags: a!tagItem_24r2(
                    text: index(
                      fv!row,
                      'recordType!{696285d3-cb21-4f27-adce-66354ebf2b89}SCA2 Tarea.fields.{e7be363c-399e-48a5-9242-3b2a65680f0f}estado',
                      null
                    ),
                    backgroundColor: rule!SCA2_D_ColorEstadoGestion(
                      index(
                        fv!row,
                        'recordType!{696285d3-cb21-4f27-adce-66354ebf2b89}SCA2 Tarea.fields.{e7be363c-399e-48a5-9242-3b2a65680f0f}estado',
                        null
                      )
                    ),
                    textColor: cons!SCA2_VAL_COLOR_BLANCO
                  ),
                  align: "CENTER"
                )
              ),
              a!gridColumn(
                label: "Asignado a",
                value: index(
                  fv!row,
                  'recordType!{696285d3-cb21-4f27-adce-66354ebf2b89}SCA2 Tarea.fields.{ca504656-ecb9-4d9a-9930-639d875198fb}asignadoA',
                  null
                )
              ),
              a!gridColumn(
                label: "Grupo",
                value: index(
                  fv!row,
                  'recordType!{696285d3-cb21-4f27-adce-66354ebf2b89}SCA2 Tarea.fields.{07a5e61d-e9af-47dd-8e7d-293ce1ff7a00}grupo',
                  null
                )
              ),
              a!gridColumn(
                label: "Caducidad",
                value: index(
                  fv!row,
                  'recordType!{696285d3-cb21-4f27-adce-66354ebf2b89}SCA2 Tarea.fields.{9630cc5f-a395-4247-9fa1-5eaf51984c08}fechaCaducidad',
                  null
                )
              ),
              a!gridColumn(
                label: "",
                value: a!linkField(
                  links: {
                    a!dynamicLink(
                      label: "Completar",
                      saveInto: {
                        a!save(
                          ri!idTareaAccion,
                          index(
                            fv!row,
                            'recordType!{696285d3-cb21-4f27-adce-66354ebf2b89}SCA2 Tarea.fields.{82a6a3b4-5afe-4dd3-a7f3-46f806490910}id',
                            null
                          )
                        ),
                        a!save(
                          ri!tipoAccion,
                          index(
                            fv!row,
                            'recordType!{696285d3-cb21-4f27-adce-66354ebf2b89}SCA2 Tarea.fields.{1a10cef3-4704-407c-8c2d-5ff372a15121}tipo',
                            null
                          )
                        ),
                        a!save(ri!accionAbierta, true)
                      },
                      showWhen: and(
                        index(
                          fv!row,
                          'recordType!{696285d3-cb21-4f27-adce-66354ebf2b89}SCA2 Tarea.fields.{e7be363c-399e-48a5-9242-3b2a65680f0f}estado',
                          null
                        ) = cons!SCA2_TXT_ESTADO_TAREA_PENDIENTE,
                        /* [R9-B B5] sin Completar si la solicitud ya está finalizada/cancelada en SCA2 */
                        not(
                          or(
                            left(local!estadoSol, 10) = cons!SCA2_TXT_ESTADO_SOL_FINALIZADA,
                            local!estadoSol = "FIN",
                            local!estadoSol = "CANCELADA"
                          )
                        ),
                        /* [R9-B B7-SI24 / B3] mismos permisos que RETOMAR en el Detalle */
                        rule!SCA2_puedeGestionarTarea(
                          tarea: fv!row,
                          nivelIntervencion: local!nivelSol,
                          codSubPerfil: local!subPerfilSol
                        ),
                        not(
                          and(
                            left(
                              upper(
                                tostring(
                                  index(
                                    fv!row,
                                    'recordType!{696285d3-cb21-4f27-adce-66354ebf2b89}SCA2 Tarea.fields.{1a10cef3-4704-407c-8c2d-5ff372a15121}tipo',
                                    null
                                  )
                                )
                              ),
                              9
                            ) = cons!SCA2_TXT_ACCION_MECANIZAR,
                            tostring(local!procesoActivoSol) = "ANL"
                          )
                        )
                      )
                    )
                  }
                )
              )
            },
            pagingSaveInto: local!pagingInfo,
            validations: {}
          )
        }
      )
    )
  )
)

)