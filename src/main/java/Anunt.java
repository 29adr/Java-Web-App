import java.time.LocalDate;

public class Anunt {
	private int idAnunt;
	private String titlu;
	private String descriere;
	private double pret_ora;
	private LocalDate data_postarii;
	private String status;
	private int idMester;
	private int idAdresa;
	private int idAdmin;
	public int getIdAnunt() {
		return idAnunt;
	}
	public void setIdAnunt(int idAnunt) {
		this.idAnunt = idAnunt;
	}
	public String getTitlu() {
		return titlu;
	}
	public void setTitlu(String titlu) {
		this.titlu = titlu;
	}
	public String getDescriere() {
		return descriere;
	}
	public void setDescriere(String descriere) {
		this.descriere = descriere;
	}
	public double getPret_ora() {
		return pret_ora;
	}
	public void setPret_ora(double pret_ora) {
		this.pret_ora = pret_ora;
	}
	public LocalDate getData_postarii() {
		return data_postarii;
	}
	public void setData_postarii(LocalDate data_postarii) {
		this.data_postarii = data_postarii;
	}
	public String getStatus() {
		return status;
	}
	public void setStatus(String status) {
		this.status = status;
	}
	public int getIdMester() {
		return idMester;
	}
	public void setIdMester(int idMester) {
		this.idMester = idMester;
	}
	public int getIdAdresa() {
		return idAdresa;
	}
	public void setIdAdresa(int idAdresa) {
		this.idAdresa = idAdresa;
	}
	public int getIdAdmin() {
		return idAdmin;
	}
	public void setIdAdmin(int idAdmin) {
		this.idAdmin = idAdmin;
	}
	
	
}
