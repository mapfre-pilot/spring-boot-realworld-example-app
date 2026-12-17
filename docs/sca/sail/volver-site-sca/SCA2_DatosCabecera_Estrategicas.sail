a!localVariables(
  local!collapseData: a!defaultValue(ri!collapseData, true),
  local!estructuraCabecera: if(a!isNullOrEmpty(ri!datosCabecera), rule!SCA2_obtenerDatosCabecera(numPoliza: ri!numPoliza, idSolicitud: ri!numSolicitud), ri!datosCabecera),
  local!nombreCompleto: concat(index(local!estructuraCabecera, "datosCliente", "nombre", null), " " , index(local!estructuraCabecera, "datosCliente", "apellidos", null)),
  local!nif: index(local!estructuraCabecera, "datosCliente", "nif", null),
  
  {
    a!cardLayout(
      contents: {
        /** LABEL **/
        a!cardLayout(
          contents: {
            a!columnsLayout(
              columns: {
                a!columnLayout(
                  contents: {
                    a!columnsLayout(
                      columns: {
                        a!columnLayout(
                          contents: {
                            a!richTextDisplayField(
                              value: a!richTextIcon(
                                icon: "arrow-left",
                                link: if(
                                  a!defaultValue(ri!esAccion, false),
                                  if(
                                    a!isNullOrEmpty(ri!linkVolverBuscador),
                                    a!safeLink(uri: a!urlForSite(sitePage: 'site!{bb62c468-0f71-4985-980a-6db65a9dc1f5}SCA2 Anulaciones.pages.{ee42d0ad-aae1-442e-be8e-3e954e6a193d}buscador'), openLinkIn: "SAME_TAB"),
                                    ri!linkVolverBuscador
                                  ),
                                  a!submitLink(
                                    saveInto: {
                                      a!save(ri!numPoliza, null),
                                      a!save(ri!numSolicitud, null),
                                      a!save(ri!revisionSolicitud, false),
                                      a!save(ri!entradaDecisora, false),
                                      a!save(ri!creacionSolicitud, false),
                                      a!save(ri!showPopup, false),
                                    }
                                  )
                                ),
                                linkStyle: "STANDALONE",
                                color: cons!SCA2_VAL_COLOR_ROJO,
                                size: "MEDIUM"
                              ),
                              /*showWhen: or(a!isNullOrEmpty(ri!showArrow), ri!showArrow)*/
                            )
                          }
                        ),
                        a!columnLayout(
                          contents: {
                            a!richTextDisplayField(
                              labelPosition: "COLLAPSED",
                              value: {
                                a!richTextItem(
                                  text: ri!numPoliza & " - " & local!nombreCompleto & " - NIF: " & local!nif,
                                  linkStyle: "STANDALONE",
                                  color: cons!SCA2_VAL_COLOR_NEGRO,
                                  size: "STANDARD",
                                  style: "STRONG"
                                )
                              }
                            )
                          },
                          width: "MEDIUM_PLUS"
                        )
                      },
                      alignVertical: "MIDDLE",
                      showDividers: true
                    )
                  }
                ),
                a!columnLayout(contents: {}),
                a!columnLayout(
                  contents: {
                    a!columnsLayout(
                      columns: {
                        a!columnLayout(contents: {}),
                        a!columnLayout(
                          contents: {
                            a!sideBySideLayout(
                              items: {
                                a!sideBySideItem(
                                  item: a!richTextDisplayField(
                                    labelPosition: "COLLAPSED",
                                    value: {
                                      a!richTextItem(
                                        text: "Más Datos",
                                        color: cons!SCA2_VAL_COLOR_NEGRO,
                                        size: "STANDARD",
                                        style: "STRONG"
                                      ),
                                      char(32),
                                      a!richTextIcon(
                                        icon: if(
                                          local!collapseData,
                                          "chevron-down",
                                          "chevron-up"
                                        ),
                                        link: a!dynamicLink(
                                          saveInto: {
                                            a!save(
                                              local!collapseData,
                                              not(local!collapseData)
                                            )
                                          }
                                        ),
                                        linkStyle: "STANDALONE",
                                        color: cons!SCA2_VAL_COLOR_NEGRO
                                      )
                                    },
                                    align: "RIGHT",
                                    marginAbove: "NONE",
                                    marginBelow: "NONE"
                                  )
                                )
                              },
                              alignVertical: "MIDDLE",
                              marginAbove: "EVEN_LESS",
                              marginBelow: "EVEN_LESS"
                            )
                          }
                        )
                      },
                      alignVertical: "MIDDLE"
                    )
                  }
                )
              },
              alignVertical: "MIDDLE"
            )
          },
          style: cons!SCA2_VAL_COLOR_GRIS_CLARO,
          marginAbove: "NONE",
          marginBelow: "NONE",
          showBorder: false()
        ),
        /** CONTENIDO **/
        a!cardLayout(
          contents: {
            rule!SCA2_MilestoneMasDatosAltaSolicitud_Estrategicas(
              numPoliza: ri!numPoliza,
              showSolicitud: or(a!isNotNullOrEmpty(ri!numSolicitud), ri!esAccion),
              estructuraCabecera: local!estructuraCabecera,
              idSolicitud:ri!numSolicitud
            )
          },
          showWhen: not(local!collapseData),
          style: cons!SCA2_VAL_COLOR_GRIS_CLARO,
          padding: "LESS",
          marginAbove: "NONE",
          marginBelow: "NONE",
          showBorder: false
        )
      },
      showBorder: false
    )
  }
)