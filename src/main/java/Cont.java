import java.time.LocalDate;

public class Cont {
	private int idCont;
	private String email;
	private String parola;
	private String telefon;
	private LocalDate data_inregistrare;
	private int idAdresa;
	public int getIdCont() {
		return idCont;
	}
	public void setIdCont(int idCont) {
		this.idCont = idCont;
	}
	public String getEmail() {
		return email;
	}
	public void setEmail(String email) {
		this.email = email;
	}
	public String getParola() {
		return parola;
	}
	public void setParola(String parola) {
		this.parola = parola;
	}
	public String getTelefon() {
		return telefon;
	}
	public void setTelefon(String telefon) {
		this.telefon = telefon;
	}
	public LocalDate getData_inregistrare() {
		return data_inregistrare;
	}
	public void setData_inregistrare(LocalDate data_inregistrare) {
		this.data_inregistrare = data_inregistrare;
	}
	public int getIdAdresa() {
		return idAdresa;
	}
	public void setIdAdresa(int idAdresa) {
		this.idAdresa = idAdresa;
	}
	
	
}
