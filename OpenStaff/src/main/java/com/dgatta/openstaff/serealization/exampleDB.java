/*
 * Click nbfs://nbhost/SystemFileSystem/Templates/Licenses/license-default.txt to change this license
 * Click nbfs://nbhost/SystemFileSystem/Templates/Classes/Class.java to edit this template
 */
package com.dgatta.openstaff.serealization;

import com.dgatta.openstaff.Exception.PathNotFoundException;
import com.dgatta.openstaff.model.Employee;
import java.io.BufferedReader;
import java.io.BufferedWriter;
import java.io.FileInputStream;
import java.io.FileNotFoundException;
import java.io.FileOutputStream;
import java.io.FileWriter;
import java.io.IOException;
import java.io.ObjectOutputStream;

/**
 *
 * @author dgatta
 */

/*
Questa la classe la utilizzo per testare l'algoritmo Java per verificare se i metodi scrivono sulle mappe,
Successivamente un'altra classe il client va a leggere il file serealizzato per vedere se il dato viene eleaborato.
Sempre in questa classe andiamo a testare la creazione di file di log che vanno a registrare ogni evento che si verifica
 */
public class exampleDB {

    public static void save(Employee employee, String file) throws PathNotFoundException {
        try {
            FileOutputStream path = new FileOutputStream(file);
            ObjectOutputStream outputFile = new ObjectOutputStream(path);

            outputFile.writeObject(employee);

            System.out.println("[LOG] file " + employee + " Caricato nel percorso " + path);
            System.out.println("[LOG] Oggetto " + outputFile + " Serealizzato e caricato in " + path.toString());

        } catch (IOException f) {
            f.printStackTrace();
        }
    }
}
