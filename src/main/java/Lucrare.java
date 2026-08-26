import java.time.LocalDate;

public class Lucrare {
	private int idLucrare;
	private LocalDate dataInceput;
	private LocalDate dataFinalizare;
	private String status;
	private double pret_final;
	private int idAnunt;
	private int idClient;
	private int idAdresa;
	public int getIdLucrare() {
		return idLucrare;
	}
	public void setIdLucrare(int idLucrare) {
		this.idLucrare = idLucrare;
	}
	public LocalDate getDataInceput() {
		return dataInceput;
	}
	public void setDataInceput(LocalDate dataInceput) {
		this.dataInceput = dataInceput;
	}
	public LocalDate getDataFinalizare() {
		return dataFinalizare;
	}
	public void setDataFinalizare(LocalDate dataFinalizare) {
		this.dataFinalizare = dataFinalizare;
	}
	public String getStatus() {
		return status;
	}
	public void setStatus(String status) {
		this.status = status;
	}
	public double getPret_final() {
		return pret_final;
	}
	public void setPret_final(double pret_final) {
		this.pret_final = pret_final;
	}
	public int getIdAnunt() {
		return idAnunt;
	}
	public void setIdAnunt(int idAnunt) {
		this.idAnunt = idAnunt;
	}
	public int getIdClient() {
		return idClient;
	}
	public void setIdClient(int idClient) {
		this.idClient = idClient;
	}
	public int getIdAdresa() {
		return idAdresa;
	}
	public void setIdAdresa(int idAdresa) {
		this.idAdresa = idAdresa;
	}
	
	
}
