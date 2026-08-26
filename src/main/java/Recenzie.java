import java.time.LocalDate;

public class Recenzie {
	private int idRecenzie;
	private String comentariu;
	private LocalDate data_recenzie;
	private int rating;
	private int idLucrare;
	public int getIdRecenzie() {
		return idRecenzie;
	}
	public void setIdRecenzie(int idRecenzie) {
		this.idRecenzie = idRecenzie;
	}
	public String getComentariu() {
		return comentariu;
	}
	public void setComentariu(String comentariu) {
		this.comentariu = comentariu;
	}
	public LocalDate getData_recenzie() {
		return data_recenzie;
	}
	public void setData_recenzie(LocalDate data_recenzie) {
		this.data_recenzie = data_recenzie;
	}
	public int getRating() {
		return rating;
	}
	public void setRating(int rating) {
		this.rating = rating;
	}
	public int getIdLucrare() {
		return idLucrare;
	}
	public void setIdLucrare(int idLucrare) {
		this.idLucrare = idLucrare;
	}
	
	
}
